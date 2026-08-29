import 'package:flutter/material.dart';

import '../../core/extensions/build_context_extensions.dart';
import '../../core/theme/pulse_spacing.dart';
import '../../core/utils/price_formatter.dart';
import 'ltr_number.dart';

/// The small colored pill showing a +/-percent change, reused in the
/// ticker row and the coin-detail header.
class ChangeTag extends StatelessWidget {
  const ChangeTag({super.key, required this.changePercent, this.fontSize = 11});

  final double changePercent;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.pulseColors;
    final isUp = changePercent >= 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colors.tagBackgroundForChange(isUp),
        borderRadius: BorderRadius.circular(PulseRadii.pill),
      ),
      child: LtrNumber(
        PriceFormatter.formatChangePercent(changePercent),
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: colors.tagForegroundForChange(isUp),
        ),
      ),
    );
  }
}
