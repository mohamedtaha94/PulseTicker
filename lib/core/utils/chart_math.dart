import 'dart:ui';

/// Pure geometry helpers that turn a raw price history into normalized
/// points for [CustomPainter]s. Ported from the design prototype's
/// `sparkPath`/`chartData` JS so the visual shape matches exactly, kept
/// side-effect-free so it's trivially unit-testable.
class ChartMath {
  const ChartMath._();

  /// Normalizes [history] into points that fit a [width]x[height] box, with
  /// [verticalPadding] reserved at the top and bottom (used by the larger
  /// detail-screen chart; pass 0 for the compact sparkline).
  static List<Offset> normalize(
    List<double> history,
    double width,
    double height, {
    double verticalPadding = 0,
  }) {
    if (history.length < 2) {
      return [Offset(width, height / 2)];
    }
    final min = history.reduce((a, b) => a < b ? a : b);
    final max = history.reduce((a, b) => a > b ? a : b);
    final range = (max - min) == 0 ? 1 : (max - min);
    final usableHeight = height - verticalPadding * 2;
    final step = width / (history.length - 1);
    return List<Offset>.generate(history.length, (i) {
      final x = i * step;
      final y =
          verticalPadding +
          usableHeight -
          ((history[i] - min) / range) * usableHeight;
      return Offset(x, y);
    });
  }
}
