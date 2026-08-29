/// Device-level network reachability, distinct from [TickerRepository]'s
/// socket-level connection status.
abstract interface class ConnectivityRepository {
  Stream<bool> watchHasInternet();

  Future<bool> hasInternet();

  Future<void> dispose();
}
