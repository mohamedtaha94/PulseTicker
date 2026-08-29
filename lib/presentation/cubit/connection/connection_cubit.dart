import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/connection_status.dart';
import '../../../domain/repositories/connectivity_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';

/// Combines socket-level status (from [TickerRepository]) with device-level
/// reachability (from [ConnectivityRepository]) into the single status the
/// UI shows. Device offline always wins — there's no point reporting the
/// socket as "reconnecting" when there's no network to reconnect over.
///
/// This cubit's state IS a [ConnectionStatus] rather than a Loading/Data/
/// Empty/Error wrapper: those four states exist to describe "do we have a
/// list of things", which doesn't apply here — the three-way status this
/// enum already encodes is the entire state space this cubit manages.
class ConnectionCubit extends Cubit<ConnectionStatus> {
  ConnectionCubit({
    required TickerRepository tickerRepository,
    required ConnectivityRepository connectivityRepository,
  }) : _tickerRepository = tickerRepository,
       _connectivityRepository = connectivityRepository,
       super(ConnectionStatus.reconnecting) {
    _init();
  }

  final TickerRepository _tickerRepository;
  final ConnectivityRepository _connectivityRepository;

  StreamSubscription<ConnectionStatus>? _socketSub;
  StreamSubscription<bool>? _connectivitySub;
  bool _hasInternet = true;
  ConnectionStatus _socketStatus = ConnectionStatus.reconnecting;

  Future<void> _init() async {
    _hasInternet = await _connectivityRepository.hasInternet();
    _connectivitySub = _connectivityRepository.watchHasInternet().listen((
      hasInternet,
    ) {
      _hasInternet = hasInternet;
      _emitCombined();
    });
    _socketSub = _tickerRepository.watchConnectionStatus().listen((status) {
      _socketStatus = status;
      _emitCombined();
    });
    await _tickerRepository.connect();
  }

  void _emitCombined() {
    if (isClosed) return;
    emit(_hasInternet ? _socketStatus : ConnectionStatus.offline);
  }

  Future<void> retry() => _tickerRepository.reconnect();

  @override
  Future<void> close() async {
    await _socketSub?.cancel();
    await _connectivitySub?.cancel();
    return super.close();
  }
}
