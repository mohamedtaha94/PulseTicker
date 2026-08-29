import 'package:flutter_test/flutter_test.dart';
import 'package:pusle_ticker/core/utils/alert_evaluator.dart';
import 'package:pusle_ticker/domain/models/price_alert.dart';

void main() {
  group('AlertEvaluator.crossesThreshold', () {
    const aboveAlert = PriceAlert(
      id: '1',
      coinSymbol: 'BTC',
      direction: AlertDirection.above,
      threshold: 100000,
    );
    const belowAlert = PriceAlert(
      id: '2',
      coinSymbol: 'ETH',
      direction: AlertDirection.below,
      threshold: 3800,
    );

    test('an "above" alert fires once price reaches the threshold', () {
      expect(AlertEvaluator.crossesThreshold(aboveAlert, 100000), isTrue);
      expect(AlertEvaluator.crossesThreshold(aboveAlert, 100001), isTrue);
      expect(AlertEvaluator.crossesThreshold(aboveAlert, 99999), isFalse);
    });

    test('a "below" alert fires once price drops to the threshold', () {
      expect(AlertEvaluator.crossesThreshold(belowAlert, 3800), isTrue);
      expect(AlertEvaluator.crossesThreshold(belowAlert, 3799), isTrue);
      expect(AlertEvaluator.crossesThreshold(belowAlert, 3801), isFalse);
    });
  });
}
