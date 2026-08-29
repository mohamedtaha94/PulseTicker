import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/alert_evaluator.dart';
import '../../../domain/models/price_alert.dart';
import '../../../domain/models/ticker.dart';
import '../../../domain/repositories/alerts_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../../notifications/alert_notifier.dart';
import 'alerts_state.dart';

/// CRUD for local price alerts, plus checking every incoming tick against
/// each alert's threshold and firing a local notification the first time
/// it's crossed (alerts don't re-fire on every subsequent tick past the
/// threshold — `triggered` latches until the user deletes/recreates it).
class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit({
    required AlertsRepository alertsRepository,
    required TickerRepository tickerRepository,
    required AlertNotifier notifier,
  }) : _alertsRepository = alertsRepository,
       _tickerRepository = tickerRepository,
       _notifier = notifier,
       super(const AlertsLoading()) {
    _init();
  }

  final AlertsRepository _alertsRepository;
  final TickerRepository _tickerRepository;
  final AlertNotifier _notifier;

  StreamSubscription<List<Ticker>>? _tickerSub;
  List<PriceAlert> _alerts = [];

  Future<void> _init() async {
    try {
      _alerts = await _alertsRepository.loadAlerts();
      _emit();
    } catch (error) {
      emit(AlertsError(error.toString()));
    }
    _tickerSub = _tickerRepository.watchTickers().listen(_checkThresholds);
  }

  Future<void> saveAlert({
    required String coinSymbol,
    required AlertDirection direction,
    required double threshold,
  }) async {
    final alert = PriceAlert(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      coinSymbol: coinSymbol,
      direction: direction,
      threshold: threshold,
    );
    await _alertsRepository.saveAlert(alert);
    _alerts = [..._alerts, alert];
    _emit();
  }

  Future<void> deleteAlert(String id) async {
    await _alertsRepository.deleteAlert(id);
    _alerts = _alerts.where((a) => a.id != id).toList();
    _emit();
  }

  void _checkThresholds(List<Ticker> tickers) {
    var changed = false;
    final updated = _alerts.map((alert) {
      if (alert.triggered) return alert;
      final matches = tickers.where((t) => t.displaySymbol == alert.coinSymbol);
      if (matches.isEmpty) return alert;
      final ticker = matches.first;
      if (ticker.price <= 0) return alert;
      if (!AlertEvaluator.crossesThreshold(alert, ticker.price)) return alert;

      changed = true;
      unawaited(_fireNotification(alert, ticker.price));
      final triggeredAlert = alert.copyWith(triggered: true);
      unawaited(_alertsRepository.saveAlert(triggeredAlert));
      return triggeredAlert;
    }).toList();

    if (changed) {
      _alerts = updated;
      _emit();
    }
  }

  Future<void> _fireNotification(PriceAlert alert, double price) {
    final direction = alert.direction == AlertDirection.above
        ? 'above'
        : 'below';
    return _notifier.showAlertTriggered(
      id: alert.id.hashCode,
      title: 'Price alert',
      body:
          '${alert.coinSymbol} crossed $direction ${alert.threshold.toStringAsFixed(2)}'
          ' (now ${price.toStringAsFixed(2)})',
    );
  }

  void _emit() {
    if (isClosed) return;
    emit(_alerts.isEmpty ? const AlertsEmpty() : AlertsData(_alerts));
  }

  @override
  Future<void> close() async {
    await _tickerSub?.cancel();
    return super.close();
  }
}
