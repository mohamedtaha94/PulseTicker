import 'package:flutter_test/flutter_test.dart';
import 'package:pusle_ticker/core/utils/currency_converter.dart';

void main() {
  group('CurrencyConverter.cryptoToFiat', () {
    test('converts a crypto amount to fiat at the given price', () {
      expect(CurrencyConverter.cryptoToFiat(2, 100), 200.0);
      expect(CurrencyConverter.cryptoToFiat(0.5, 108450.32), 54225.16);
    });

    test('rounds to 2 decimal places', () {
      expect(CurrencyConverter.cryptoToFiat(1, 0.6841234), 0.68);
    });
  });

  group('CurrencyConverter.fiatToCrypto', () {
    test('converts a fiat amount to crypto at the given price', () {
      expect(CurrencyConverter.fiatToCrypto(200, 100), 2.0);
    });

    test('guards against a zero price instead of dividing by zero', () {
      expect(CurrencyConverter.fiatToCrypto(200, 0), 0);
    });

    test('guards against a negative price', () {
      expect(CurrencyConverter.fiatToCrypto(200, -5), 0);
    });
  });

  group('CurrencyConverter.parseAmount', () {
    test('parses a valid numeric string', () {
      expect(CurrencyConverter.parseAmount('1.5'), 1.5);
    });

    test('treats empty input as zero', () {
      expect(CurrencyConverter.parseAmount(''), 0);
    });

    test('treats invalid input as zero', () {
      expect(CurrencyConverter.parseAmount('abc'), 0);
    });
  });
}
