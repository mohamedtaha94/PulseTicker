import 'package:flutter_test/flutter_test.dart';
import 'package:pusle_ticker/core/utils/currency_math.dart';

void main() {
  group('CurrencyMath.convertFromUsd', () {
    test('returns the raw amount unchanged for USD', () {
      expect(CurrencyMath.convertFromUsd(100, 'USD', const {'EUR': 0.86}), 100);
    });

    test('applies the rate for a known currency', () {
      expect(
        CurrencyMath.convertFromUsd(100, 'EUR', const {'EUR': 0.86}),
        86.0,
      );
    });

    test('falls back to the raw USD amount when the rate is missing', () {
      expect(CurrencyMath.convertFromUsd(100, 'AED', const {'EUR': 0.86}), 100);
    });

    test('falls back to the raw USD amount for a zero rate', () {
      expect(CurrencyMath.convertFromUsd(100, 'EUR', const {'EUR': 0}), 100);
    });

    test('falls back to the raw USD amount for a negative rate', () {
      expect(CurrencyMath.convertFromUsd(100, 'EUR', const {'EUR': -1}), 100);
    });
  });
}
