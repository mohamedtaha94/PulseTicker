import '../models/price_alert.dart';

abstract interface class AlertsRepository {
  Future<List<PriceAlert>> loadAlerts();

  Future<void> saveAlert(PriceAlert alert);

  Future<void> deleteAlert(String id);
}
