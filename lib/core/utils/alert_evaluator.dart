import '../../domain/models/price_alert.dart';

/// Pure threshold-crossing check, extracted out of AlertsCubit so the
/// trigger rule is unit-testable without a running cubit/stream.
class AlertEvaluator {
  const AlertEvaluator._();

  static bool crossesThreshold(PriceAlert alert, double price) {
    return switch (alert.direction) {
      AlertDirection.above => price >= alert.threshold,
      AlertDirection.below => price <= alert.threshold,
    };
  }
}
