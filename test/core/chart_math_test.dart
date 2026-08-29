import 'package:flutter_test/flutter_test.dart';
import 'package:pusle_ticker/core/utils/chart_math.dart';

void main() {
  group('ChartMath.normalize', () {
    test('returns a single trailing point for fewer than 2 samples', () {
      final points = ChartMath.normalize([100], 64, 26);
      expect(points, hasLength(1));
      expect(points.single.dx, 64);
    });

    test('spreads points evenly across the given width', () {
      final points = ChartMath.normalize([1, 2, 3, 4], 30, 10);
      expect(points, hasLength(4));
      expect(points.first.dx, 0);
      expect(points.last.dx, 30);
    });

    test('maps the minimum value to the bottom and maximum to the top', () {
      final points = ChartMath.normalize([10, 20, 0, 20], 40, 20);
      final minPoint = points[2];
      final maxPoint = points[1];
      expect(minPoint.dy, 20);
      expect(maxPoint.dy, 0);
    });

    test('does not divide by zero when all samples are equal', () {
      final points = ChartMath.normalize([5, 5, 5], 30, 10);
      expect(points.every((p) => p.dy == 10), isTrue);
    });

    test('reserves verticalPadding at the top and bottom', () {
      final points = ChartMath.normalize([0, 10], 20, 100, verticalPadding: 10);
      // max value (10) maps to the padded top, min value (0) to padded bottom.
      expect(points[1].dy, 10);
      expect(points[0].dy, 90);
    });
  });
}
