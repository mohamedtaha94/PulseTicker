/// USD-based foreign exchange rates for the app's supported display
/// currencies. Refreshed roughly daily (the upstream source itself only
/// updates about that often) rather than polled aggressively — this is
/// display conversion, not a trading feed.
abstract interface class FxRateRepository {
  /// Returns the latest known rates keyed by ISO currency code (e.g. `EUR`
  /// -> `0.86`, meaning 1 USD = 0.86 EUR). Falls back to a cached snapshot
  /// if a fresh fetch fails, and to an empty map (treated as "no
  /// conversion, show raw USD values") if there's neither a fresh fetch nor
  /// a cache — this never throws or blocks the caller.
  Future<Map<String, double>> getRates();
}
