/// Pure backoff-delay calculation, extracted out of TickerRepositoryImpl so
/// the growth curve is unit-testable without a running socket.
class ReconnectBackoff {
  const ReconnectBackoff._();

  /// Doubles [baseDelay] per attempt (0-indexed), capped at [maxDelay] so a
  /// prolonged outage still probes roughly every [maxDelay] instead of
  /// backing off indefinitely and taking minutes to notice the feed is
  /// back.
  static Duration delayForAttempt(
    int attempt, {
    required Duration baseDelay,
    required Duration maxDelay,
  }) {
    final scaledMicroseconds = baseDelay.inMicroseconds * (1 << attempt);
    final scaled = Duration(microseconds: scaledMicroseconds);
    return scaled > maxDelay ? maxDelay : scaled;
  }
}
