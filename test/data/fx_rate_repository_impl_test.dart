import 'package:flutter_test/flutter_test.dart';
import 'package:pusle_ticker/data/datasources/fx_rate_remote_data_source.dart';
import 'package:pusle_ticker/data/datasources/local_fx_rate_cache_data_source.dart';
import 'package:pusle_ticker/data/repositories/fx_rate_repository_impl.dart';

class _FakeRemote implements FxRateRemoteDataSource {
  _FakeRemote({this.result, this.error});

  final Map<String, double>? result;
  final Object? error;
  int callCount = 0;

  @override
  Future<Map<String, double>> fetchRates() async {
    callCount++;
    if (error != null) throw error!;
    return result!;
  }
}

class _FakeCache implements LocalFxRateCacheDataSource {
  ({Map<String, double> rates, DateTime fetchedAt})? stored;

  @override
  ({Map<String, double> rates, DateTime fetchedAt})? readCachedRates() =>
      stored;

  @override
  Future<void> writeCachedRates(
    Map<String, double> rates,
    DateTime fetchedAt,
  ) async {
    stored = (rates: rates, fetchedAt: fetchedAt);
  }
}

void main() {
  group('FxRateRepositoryImpl.getRates', () {
    test('fetches and caches on a cold start with no cache', () async {
      final remote = _FakeRemote(result: const {'EUR': 0.86});
      final cache = _FakeCache();
      final repo = FxRateRepositoryImpl(remote: remote, cache: cache);

      final rates = await repo.getRates();

      expect(rates, {'EUR': 0.86});
      expect(remote.callCount, 1);
      expect(cache.stored?.rates, {'EUR': 0.86});
    });

    test('reuses a fresh cache without refetching', () async {
      final remote = _FakeRemote(result: const {'EUR': 0.86});
      final cache = _FakeCache()
        ..stored = (rates: const {'GBP': 0.74}, fetchedAt: DateTime.now());
      final repo = FxRateRepositoryImpl(remote: remote, cache: cache);

      final rates = await repo.getRates();

      expect(rates, {'GBP': 0.74});
      expect(remote.callCount, 0);
    });

    test(
      'refetches once the cache is older than the refresh interval',
      () async {
        final remote = _FakeRemote(result: const {'EUR': 0.9});
        final cache = _FakeCache()
          ..stored = (
            rates: const {'EUR': 0.86},
            fetchedAt: DateTime.now().subtract(const Duration(days: 2)),
          );
        final repo = FxRateRepositoryImpl(remote: remote, cache: cache);

        final rates = await repo.getRates();

        expect(rates, {'EUR': 0.9});
        expect(remote.callCount, 1);
      },
    );

    test('falls back to a stale cache when the fetch fails', () async {
      final remote = _FakeRemote(
        error: const FxRateFetchException('network down'),
      );
      final cache = _FakeCache()
        ..stored = (
          rates: const {'EUR': 0.86},
          fetchedAt: DateTime.now().subtract(const Duration(days: 2)),
        );
      final repo = FxRateRepositoryImpl(remote: remote, cache: cache);

      final rates = await repo.getRates();

      expect(rates, {'EUR': 0.86});
    });

    test(
      'falls back to an empty map with neither a cache nor a working fetch',
      () async {
        final remote = _FakeRemote(
          error: const FxRateFetchException('network down'),
        );
        final cache = _FakeCache();
        final repo = FxRateRepositoryImpl(remote: remote, cache: cache);

        final rates = await repo.getRates();

        expect(rates, isEmpty);
      },
    );
  });
}
