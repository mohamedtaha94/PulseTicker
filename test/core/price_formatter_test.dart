import 'package:flutter_test/flutter_test.dart';
import 'package:pusle_ticker/core/utils/price_formatter.dart';

void main() {
  group('PriceFormatter.formatPrice', () {
    test('uses 2 decimal digits for values >= 10', () {
      expect(PriceFormatter.formatPrice(108450.32, 'USD'), r'$108,450.32');
    });

    test('uses 4 decimal digits for values < 10', () {
      expect(PriceFormatter.formatPrice(0.684, 'USD'), r'$0.6840');
    });

    test('respects the requested currency symbol', () {
      expect(PriceFormatter.formatPrice(100, 'EUR'), contains('€'));
      expect(PriceFormatter.formatPrice(100, 'GBP'), contains('£'));
    });
  });

  group('PriceFormatter.formatChangePercent', () {
    test('prefixes positive changes with a plus sign', () {
      expect(PriceFormatter.formatChangePercent(2.1), '+2.10%');
    });

    test('keeps the minus sign for negative changes without adding one', () {
      expect(PriceFormatter.formatChangePercent(-1.3), '-1.30%');
    });

    test('treats exactly zero as non-negative', () {
      expect(PriceFormatter.formatChangePercent(0), '+0.00%');
    });
  });
}
