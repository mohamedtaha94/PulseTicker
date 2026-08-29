/// Pure USD -> display-currency conversion, extracted out of the widgets
/// that show a price so it's directly unit-testable — same pattern as
/// ChartMath/PriceFormatter/AlertEvaluator.
class CurrencyMath {
  const CurrencyMath._();

  /// Converts a raw USD amount into [currencyCode] using [ratesByCurrency]
  /// (USD-based rates, e.g. `{'EUR': 0.86}`). Falls back to the raw USD
  /// amount — rather than a wrong or crashing result — whenever the target
  /// currency isn't USD but has no usable rate: missing from the map, or a
  /// non-positive value (corrupted/malformed data).
  static double convertFromUsd(
    double usdAmount,
    String currencyCode,
    Map<String, double> ratesByCurrency,
  ) {
    if (currencyCode == 'USD') return usdAmount;
    final rate = ratesByCurrency[currencyCode];
    if (rate == null || rate <= 0) return usdAmount;
    return usdAmount * rate;
  }
}
