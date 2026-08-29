import '../../../domain/models/price_alert.dart';

sealed class AlertsState {
  const AlertsState();
}

class AlertsLoading extends AlertsState {
  const AlertsLoading();
}

class AlertsData extends AlertsState {
  const AlertsData(this.alerts);

  final List<PriceAlert> alerts;
}

class AlertsEmpty extends AlertsState {
  const AlertsEmpty();
}

class AlertsError extends AlertsState {
  const AlertsError(this.message);

  final String message;
}
