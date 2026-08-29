import 'package:flutter_test/flutter_test.dart';
import 'package:pusle_ticker/core/utils/reconnect_backoff.dart';

void main() {
  group('ReconnectBackoff.delayForAttempt', () {
    const base = Duration(seconds: 1);
    const max = Duration(seconds: 30);

    test('doubles the delay each attempt', () {
      expect(
        ReconnectBackoff.delayForAttempt(0, baseDelay: base, maxDelay: max),
        const Duration(seconds: 1),
      );
      expect(
        ReconnectBackoff.delayForAttempt(1, baseDelay: base, maxDelay: max),
        const Duration(seconds: 2),
      );
      expect(
        ReconnectBackoff.delayForAttempt(2, baseDelay: base, maxDelay: max),
        const Duration(seconds: 4),
      );
      expect(
        ReconnectBackoff.delayForAttempt(3, baseDelay: base, maxDelay: max),
        const Duration(seconds: 8),
      );
    });

    test('caps growth at maxDelay instead of growing unbounded', () {
      expect(
        ReconnectBackoff.delayForAttempt(10, baseDelay: base, maxDelay: max),
        max,
      );
      expect(
        ReconnectBackoff.delayForAttempt(20, baseDelay: base, maxDelay: max),
        max,
      );
    });
  });
}
