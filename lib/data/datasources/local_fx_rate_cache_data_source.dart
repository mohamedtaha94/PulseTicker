import 'package:hive_flutter/hive_flutter.dart';

/// Caches the last-fetched FX rates plus when they were fetched, so a
/// roughly-daily refresh cadence can be enforced without polling — same
/// plain-map-in-a-box pattern as [HiveTickerCacheDataSource], for the same
/// reason: this is a display cache, not a source of truth.
abstract interface class LocalFxRateCacheDataSource {
  ({Map<String, double> rates, DateTime fetchedAt})? readCachedRates();

  Future<void> writeCachedRates(Map<String, double> rates, DateTime fetchedAt);
}

class HiveFxRateCacheDataSource implements LocalFxRateCacheDataSource {
  HiveFxRateCacheDataSource(this._box);

  static const String boxName = 'fx_rate_cache';
  static const String _key = 'snapshot';

  final Box<dynamic> _box;

  @override
  ({Map<String, double> rates, DateTime fetchedAt})? readCachedRates() {
    final raw = _box.get(_key);
    if (raw is! Map) return null;
    final ratesRaw = raw['rates'];
    final fetchedAtMillis = raw['fetchedAtMillis'];
    if (ratesRaw is! Map || fetchedAtMillis is! int) return null;
    final rates = ratesRaw.map(
      (key, value) => MapEntry(key as String, (value as num).toDouble()),
    );
    return (
      rates: rates,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(fetchedAtMillis),
    );
  }

  @override
  Future<void> writeCachedRates(Map<String, double> rates, DateTime fetchedAt) {
    return _box.put(_key, {
      'rates': rates,
      'fetchedAtMillis': fetchedAt.millisecondsSinceEpoch,
    });
  }
}
