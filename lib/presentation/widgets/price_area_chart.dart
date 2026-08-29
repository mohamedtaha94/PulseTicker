import 'package:flutter/material.dart';

import '../../core/utils/chart_math.dart';

/// The coin-detail screen's larger area+line chart with a pulsing dot on
/// the most recent point, mirroring the design's 300x140 SVG + CSS
/// `ptPulseRing`/`ptBlink` keyframes.
class PriceAreaChart extends StatefulWidget {
  const PriceAreaChart({super.key, required this.history, required this.color});

  final List<double> history;
  final Color color;

  @override
  State<PriceAreaChart> createState() => _PriceAreaChartState();
}

class _PriceAreaChartState extends State<PriceAreaChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, _) => CustomPaint(
          size: const Size(double.infinity, 140),
          painter: _AreaChartPainter(
            history: widget.history,
            color: widget.color,
            pulseT: _pulseController.value,
          ),
        ),
      ),
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  _AreaChartPainter({
    required this.history,
    required this.color,
    required this.pulseT,
  });

  final List<double> history;
  final Color color;
  final double pulseT;

  static const double _verticalPadding = 10;

  @override
  void paint(Canvas canvas, Size size) {
    if (history.length < 2) return;
    final points = ChartMath.normalize(
      history,
      size.width,
      size.height,
      verticalPadding: _verticalPadding,
    );

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      linePath.lineTo(point.dx, point.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    canvas.drawPath(areaPath, Paint()..color = color.withValues(alpha: 0.12));
    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    final last = points.last;
    canvas.drawCircle(last, 4, Paint()..color = color);

    // Pulse ring: scale 0.6 -> 2.6 while fading out, matching ptPulseRing.
    final ringScale = 0.6 + (2.6 - 0.6) * pulseT;
    final ringOpacity = pulseT < 0.7 ? 0.85 : 0.85 * (1 - (pulseT - 0.7) / 0.3);
    canvas.drawCircle(
      last,
      4 * ringScale,
      Paint()
        ..color = color.withValues(alpha: ringOpacity.clamp(0, 1).toDouble()),
    );
  }

  @override
  bool shouldRepaint(covariant _AreaChartPainter oldDelegate) =>
      oldDelegate.history != history ||
      oldDelegate.pulseT != pulseT ||
      oldDelegate.color != color;
}
