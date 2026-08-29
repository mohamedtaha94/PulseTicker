import '../../domain/repositories/fx_rate_repository.dart';
import '../datasources/fx_rate_remote_data_source.dart';
import '../datasources/local_fx_rate_cache_data_source.dart';

class FxRateRepositoryImpl implements FxRateRepository {
  FxRateRepositoryImpl({
    required FxRateRemoteDataSource remote,
    required LocalFxRateCacheDataSource cache,
    Duration refreshInterval = const Duration(hours: 24),
  }) : _remote = remote,
       _cache = cache,
       _refreshInterval = refreshInterval;

  final FxRateRemoteDataSource _remote;
  final LocalFxRateCacheDataSource _cache;
  final Duration _refreshInterval;

  @override
  Future<Map<String, double>> getRates() async {
    final cached = _cache.readCachedRates();
    final isFresh =
        cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _refreshInterval;
    if (isFresh) return cached.rates;

    try {
      final rates = await _remote.fetchRates();
      await _cache.writeCachedRates(rates, DateTime.now());
      return rates;
    } catch (_) {
      // Stale cache beats no conversion at all; an empty map (no cache, no
      // network — e.g. first-ever launch offline) means callers fall back
      // to showing raw USD values rather than crashing or blocking.
      return cached?.rates ?? const {};
    }
  }
}
