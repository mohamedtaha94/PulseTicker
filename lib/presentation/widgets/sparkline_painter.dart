import 'package:flutter/material.dart';

import '../../core/utils/chart_math.dart';

/// Compact inline chart used in ticker list rows — mirrors the design's
/// 64x26 SVG polyline.
class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.history,
    required this.color,
    this.size = const Size(64, 26),
  });

  final List<double> history;
  final Color color;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: size,
      child: CustomPaint(
        painter: _SparklinePainter(history: history, color: color),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.history, required this.color});

  final List<double> history;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (history.length < 2) return;
    final points = ChartMath.normalize(history, size.width, size.height);
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.history != history || oldDelegate.color != color;
}
