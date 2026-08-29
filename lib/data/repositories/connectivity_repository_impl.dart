import 'package:connectivity_plus/connectivity_plus.dart';

import '../../domain/repositories/connectivity_repository.dart';

class ConnectivityRepositoryImpl implements ConnectivityRepository {
  ConnectivityRepositoryImpl(this._connectivity);

  final Connectivity _connectivity;

  @override
  Stream<bool> watchHasInternet() =>
      _connectivity.onConnectivityChanged.map(_hasInternet);

  @override
  Future<bool> hasInternet() async =>
      _hasInternet(await _connectivity.checkConnectivity());

  bool _hasInternet(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  @override
  Future<void> dispose() async {}
}
