import 'dart:async';
import 'dart:math' as math;

import '../../core/constants/app_constants.dart';
import '../../core/utils/reconnect_backoff.dart';
import '../../domain/models/connection_status.dart';
import '../../domain/models/order_book_row.dart';
import '../../domain/models/ticker.dart';
import '../../domain/repositories/ticker_repository.dart';
import '../datasources/binance_websocket_data_source.dart';
import '../datasources/local_ticker_cache_data_source.dart';
import '../models/binance_ticker_payload.dart';

/// Talks to Binance's public combined ticker stream and, on demand, a
/// per-symbol depth stream. Owns reconnect/backoff for both sockets and
/// keeps an in-memory snapshot so late subscribers get the current state
/// immediately instead of waiting for the next tick.
class TickerRepositoryImpl implements TickerRepository {
  TickerRepositoryImpl({
    required BinanceWebSocketDataSource tickerSocket,
    required BinanceWebSocketDataSource depthSocket,
    required LocalTickerCacheDataSource cache,
  }) : _tickerSocket = tickerSocket,
       _depthSocket = depthSocket,
       _cache = cache {
    _tickers = {
      for (final symbol in AppConstants.trackedSymbols)
        symbol.displaySymbol: Ticker(
          binanceSymbol: symbol.binanceSymbol,
          displaySymbol: symbol.displaySymbol,
          name: symbol.name,
          price: 0,
          changePercent: 0,
          priceHistory: const [],
        ),
    };
    final cached = _cache.readCachedTickers();
    for (final ticker in cached) {
      _tickers[ticker.displaySymbol] = ticker;
    }
  }

  final BinanceWebSocketDataSource _tickerSocket;
  final BinanceWebSocketDataSource _depthSocket;
  final LocalTickerCacheDataSource _cache;

  late final Map<String, Ticker> _tickers;
  StreamSubscription<Map<String, dynamic>>? _tickerSub;
  StreamSubscription<Map<String, dynamic>>? _depthSub;

  final StreamController<List<Ticker>> _tickersController =
      StreamController<List<Ticker>>.broadcast();
  final StreamController<ConnectionStatus> _statusController =
      StreamController<ConnectionStatus>.broadcast();

  /// Closes the depth socket once the detail screen that opened it goes
  /// away (its `CoinDetailCubit.close()` cancels this subscription) instead
  /// of leaving a per-symbol WebSocket connected for the rest of the app's
  /// lifetime after a single visit.
  late final StreamController<OrderBook> _orderBookController =
      StreamController<OrderBook>.broadcast(
        onCancel: () {
          _activeDepthSymbol = null;
          unawaited(_depthSub?.cancel());
          _depthSub = null;
          unawaited(_depthSocket.close());
        },
      );

  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _manuallyPaused = false;
  bool _disposed = false;
  String? _activeDepthSymbol;

  @override
  Stream<List<Ticker>> watchTickers() => _tickersController.stream;

  @override
  Stream<ConnectionStatus> watchConnectionStatus() => _statusController.stream;

  @override
  Stream<OrderBook> watchOrderBook(String displaySymbol) {
    if (_activeDepthSymbol != displaySymbol) {
      _activeDepthSymbol = displaySymbol;
      unawaited(_connectDepthSocket(displaySymbol));
    }
    return _orderBookController.stream;
  }

  @override
  List<Ticker> get lastKnownTickers => _tickers.values.toList(growable: false);

  @override
  Future<void> connect() async {
    _manuallyPaused = false;
    _reconnectTimer?.cancel();
    await _connectTickerSocket();
  }

  @override
  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    await _tickerSub?.cancel();
    _tickerSub = null;
    await _tickerSocket.close();
    await _depthSub?.cancel();
    _depthSub = null;
    await _depthSocket.close();
  }

  @override
  Future<void> reconnect() async {
    _reconnectAttempt = 0;
    _reconnectTimer?.cancel();
    await _connectTickerSocket();
  }

  @override
  Future<void> pause() async {
    _manuallyPaused = true;
    await disconnect();
  }

  @override
  Future<void> resume() async {
    if (!_manuallyPaused) return;
    await connect();
  }

  Future<void> _connectTickerSocket() async {
    if (_disposed) return;
    final streams = AppConstants.trackedSymbols
        .map((s) => '${s.binanceSymbol}@ticker')
        .join('/');
    final url = '${AppConstants.binanceWsBase}/stream?streams=$streams';

    try {
      await _tickerSocket.connect(url);
      _statusController.add(ConnectionStatus.connected);
      _reconnectAttempt = 0;
      await _tickerSub?.cancel();
      _tickerSub = _tickerSocket.messages.listen(
        _handleTickerMessage,
        onError: (Object error) => _scheduleReconnect(),
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _handleTickerMessage(Map<String, dynamic> json) {
    final streamName = json['stream'] as String?;
    final data = json['data'];
    if (streamName == null || data is! Map<String, dynamic>) return;

    final BinanceTickerPayload payload;
    try {
      payload = BinanceTickerPayload.fromJson(data);
    } catch (_) {
      return;
    }

    final symbol = AppConstants.trackedSymbols.firstWhereOrNull(
      (s) => s.binanceSymbol == payload.symbol.toLowerCase(),
    );
    if (symbol == null) return;

    final price = double.tryParse(payload.lastPrice);
    final changePercent = double.tryParse(payload.priceChangePercent);
    if (price == null || changePercent == null) return;

    final previous = _tickers[symbol.displaySymbol];
    final history = [...?previous?.priceHistory, price];
    final trimmedHistory = history.length > AppConstants.priceHistoryWindow
        ? history.sublist(history.length - AppConstants.priceHistoryWindow)
        : history;

    _tickers[symbol.displaySymbol] = Ticker(
      binanceSymbol: symbol.binanceSymbol,
      displaySymbol: symbol.displaySymbol,
      name: symbol.name,
      price: price,
      changePercent: changePercent,
      priceHistory: trimmedHistory,
    );

    final snapshot = _tickers.values.toList(growable: false);
    _tickersController.add(snapshot);
    unawaited(_cache.writeCachedTickers(snapshot));
  }

  void _scheduleReconnect() {
    if (_disposed || _manuallyPaused) return;
    _statusController.add(ConnectionStatus.reconnecting);
    final attempt = math.min(
      _reconnectAttempt,
      AppConstants.reconnectMaxAttemptsForBackoff,
    );
    final delay = ReconnectBackoff.delayForAttempt(
      attempt,
      baseDelay: AppConstants.reconnectBaseDelay,
      maxDelay: AppConstants.reconnectMaxDelay,
    );
    _reconnectAttempt++;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, _connectTickerSocket);
  }

  Future<void> _connectDepthSocket(String displaySymbol) async {
    final symbol = AppConstants.trackedSymbols.firstWhereOrNull(
      (s) => s.displaySymbol == displaySymbol,
    );
    if (symbol == null) return;

    final url =
        '${AppConstants.binanceWsBase}/ws/${symbol.binanceSymbol}@depth${AppConstants.orderBookDepth}@100ms';
    try {
      await _depthSocket.connect(url);
      await _depthSub?.cancel();
      _depthSub = _depthSocket.messages.listen(
        _handleDepthMessage,
        onError: (_) {},
      );
    } catch (_) {
      // Order book is a secondary detail-screen feature; a failed depth
      // connection doesn't affect the primary ticker stream or its retries.
    }
  }

  void _handleDepthMessage(Map<String, dynamic> json) {
    final BinanceDepthPayload payload;
    try {
      payload = BinanceDepthPayload.fromJson(json);
    } catch (_) {
      return;
    }
    final bids = _toRows(payload.bids);
    final asks = _toRows(payload.asks);
    _orderBookController.add(OrderBook(bids: bids, asks: asks));
  }

  List<OrderBookRow> _toRows(List<List<String>> levels) => levels
      .map((level) {
        final price = double.tryParse(level.elementAtOrNull(0) ?? '');
        final size = double.tryParse(level.elementAtOrNull(1) ?? '');
        if (price == null || size == null) return null;
        return OrderBookRow(price: price, size: size);
      })
      .whereType<OrderBookRow>()
      .toList(growable: false);

  @override
  Future<void> dispose() async {
    _disposed = true;
    _reconnectTimer?.cancel();
    await disconnect();
    await _tickersController.close();
    await _statusController.close();
    await _orderBookController.close();
  }
}

extension _FirstWhereOrNull<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

extension _ElementAtOrNull<T> on List<T> {
  T? elementAtOrNull(int index) =>
      index >= 0 && index < length ? this[index] : null;
}
