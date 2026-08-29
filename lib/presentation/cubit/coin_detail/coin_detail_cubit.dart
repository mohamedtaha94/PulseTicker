import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/order_book_row.dart';
import '../../../domain/models/ticker.dart';
import '../../../domain/repositories/ticker_repository.dart';
import 'coin_detail_state.dart';

/// Live price + rolling history for a single symbol, plus its order book.
/// One instance per detail-screen visit (created via GetIt factory) so
/// closing the screen tears down its order-book subscription instead of
/// leaking it across navigations.
class CoinDetailCubit extends Cubit<CoinDetailState> {
  CoinDetailCubit({
    required TickerRepository tickerRepository,
    required String displaySymbol,
  }) : _tickerRepository = tickerRepository,
       _displaySymbol = displaySymbol,
       super(const CoinDetailLoading()) {
    _init();
  }

  final TickerRepository _tickerRepository;
  final String _displaySymbol;

  StreamSubscription<List<Ticker>>? _tickerSub;
  StreamSubscription<OrderBook>? _orderBookSub;
  Ticker? _latestTicker;
  OrderBook _latestOrderBook = OrderBook.empty;

  void _init() {
    _tickerSub = _tickerRepository.watchTickers().listen((tickers) {
      final match = tickers.where((t) => t.displaySymbol == _displaySymbol);
      _latestTicker = match.isEmpty ? null : match.first;
      _emit();
    }, onError: (Object error) => emit(CoinDetailError(error.toString())));
    _orderBookSub = _tickerRepository.watchOrderBook(_displaySymbol).listen((
      book,
    ) {
      _latestOrderBook = book;
      _emit();
    });
  }

  void _emit() {
    if (isClosed) return;
    final ticker = _latestTicker;
    if (ticker == null || ticker.price <= 0) {
      emit(const CoinDetailEmpty());
      return;
    }
    emit(CoinDetailData(ticker: ticker, orderBook: _latestOrderBook));
  }

  @override
  Future<void> close() async {
    await _tickerSub?.cancel();
    await _orderBookSub?.cancel();
    return super.close();
  }
}
