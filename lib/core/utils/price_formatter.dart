import 'package:intl/intl.dart';

/// Pure price/percent formatting, extracted so it isn't duplicated across
/// the list row, detail header and order book widgets.
class PriceFormatter {
  const PriceFormatter._();

  static String formatPrice(double value, String currencyCode) {
    final digits = value < 10 ? 4 : 2;
    final format = NumberFormat.currency(
      locale: 'en_US',
      name: currencyCode,
      symbol: _symbolFor(currencyCode),
      decimalDigits: digits,
    );
    return format.format(value);
  }

  static String formatChangePercent(double value) {
    final sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  static String _symbolFor(String currencyCode) {
    switch (currencyCode) {
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'AED':
        return 'AED ';
      case 'USD':
      default:
        return r'$';
    }
  }
}
