import 'package:hive_flutter/hive_flutter.dart';

import '../../domain/models/price_alert.dart';
import '../../domain/repositories/alerts_repository.dart';

class HiveAlertsRepository implements AlertsRepository {
  HiveAlertsRepository(this._box);

  static const String boxName = 'price_alerts';

  final Box<dynamic> _box;

  @override
  Future<List<PriceAlert>> loadAlerts() async => _box.values
      .whereType<Map<dynamic, dynamic>>()
      .map((entry) => _fromMap(entry.cast<String, dynamic>()))
      .toList(growable: false);

  @override
  Future<void> saveAlert(PriceAlert alert) => _box.put(alert.id, _toMap(alert));

  @override
  Future<void> deleteAlert(String id) => _box.delete(id);

  Map<String, dynamic> _toMap(PriceAlert alert) => {
    'id': alert.id,
    'coinSymbol': alert.coinSymbol,
    'direction': alert.direction.name,
    'threshold': alert.threshold,
    'triggered': alert.triggered,
  };

  PriceAlert _fromMap(Map<String, dynamic> map) => PriceAlert(
    id: map['id'] as String,
    coinSymbol: map['coinSymbol'] as String,
    direction: AlertDirection.values.byName(map['direction'] as String),
    threshold: (map['threshold'] as num).toDouble(),
    triggered: map['triggered'] as bool? ?? false,
  );
}
