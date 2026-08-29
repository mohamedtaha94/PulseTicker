/// Pure two-way crypto↔fiat conversion math for the coin-detail converter
/// card. This does not call any FX-rates API — "currency" is a display
/// label only here, exactly like the Settings currency picker elsewhere in
/// the app: both relabel the coin's own USD-denominated price rather than
/// actually converting it. Kept pure/side-effect-free so it's directly
/// unit-testable, same pattern as ChartMath/PriceFormatter/AlertEvaluator.
class CurrencyConverter {
  const CurrencyConverter._();

  /// Parses user input, treating empty/invalid text as zero rather than
  /// throwing — the converter fields are meant to tolerate a
  /// mid-edit/cleared input without crashing.
  static double parseAmount(String text) => double.tryParse(text) ?? 0;

  /// Crypto amount -> fiat amount at [price], rounded to 2 decimal places
  /// (fiat display precision).
  static double cryptoToFiat(double cryptoAmount, double price) =>
      double.parse((cryptoAmount * price).toStringAsFixed(2));

  /// Fiat amount -> crypto amount at [price]. Guards against a zero/negative
  /// price (no live tick yet) rather than dividing by zero.
  static double fiatToCrypto(double fiatAmount, double price) {
    if (price <= 0) return 0;
    return fiatAmount / price;
  }
}
