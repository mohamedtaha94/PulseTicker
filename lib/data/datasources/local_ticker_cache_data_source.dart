import 'package:hive_flutter/hive_flutter.dart';

import '../../domain/models/ticker.dart';

/// Caches the last-known ticker snapshot so the list isn't blank on a cold
/// start with no internet. Stored as plain maps (no generated Hive
/// TypeAdapter needed) — this data is a display cache, not a source of
/// truth, so a hand-rolled map shape is simpler to evolve than codegen.
abstract interface class LocalTickerCacheDataSource {
  List<Ticker> readCachedTickers();

  Future<void> writeCachedTickers(List<Ticker> tickers);
}

class HiveTickerCacheDataSource implements LocalTickerCacheDataSource {
  HiveTickerCacheDataSource(this._box);

  static const String boxName = 'ticker_cache';
  static const String _key = 'snapshot';

  final Box<dynamic> _box;

  @override
  List<Ticker> readCachedTickers() {
    final raw = _box.get(_key);
    if (raw is! List) return const [];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map((entry) => _tickerFromMap(entry.cast<String, dynamic>()))
        .toList(growable: false);
  }

  @override
  Future<void> writeCachedTickers(List<Ticker> tickers) {
    final serialized = tickers.map(_tickerToMap).toList(growable: false);
    return _box.put(_key, serialized);
  }

  Map<String, dynamic> _tickerToMap(Ticker ticker) => {
    'binanceSymbol': ticker.binanceSymbol,
    'displaySymbol': ticker.displaySymbol,
    'name': ticker.name,
    'price': ticker.price,
    'changePercent': ticker.changePercent,
    'priceHistory': ticker.priceHistory,
  };

  Ticker _tickerFromMap(Map<String, dynamic> map) => Ticker(
    binanceSymbol: map['binanceSymbol'] as String,
    displaySymbol: map['displaySymbol'] as String,
    name: map['name'] as String,
    price: (map['price'] as num).toDouble(),
    changePercent: (map['changePercent'] as num).toDouble(),
    priceHistory: (map['priceHistory'] as List)
        .map((v) => (v as num).toDouble())
        .toList(growable: false),
  );
}
