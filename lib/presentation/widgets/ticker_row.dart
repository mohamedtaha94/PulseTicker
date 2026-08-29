import 'package:flutter/material.dart';

import '../../core/extensions/build_context_extensions.dart';
import '../../core/theme/pulse_spacing.dart';
import '../../domain/models/ticker.dart';
import 'change_tag.dart';
import 'price_text.dart';
import 'sparkline_painter.dart';

/// A single row in the ticker list: symbol badge, name, sparkline, price
/// and change pill. Pure presentation — currency conversion/formatting is
/// delegated to [PriceText] so this widget stays a dumb renderer.
class TickerRow extends StatelessWidget {
  const TickerRow({super.key, required this.ticker, required this.onTap});

  final Ticker ticker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.pulseColors;
    final lineColor = colors.forChange(ticker.isUp);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: PulseSpacing.lg,
          vertical: PulseSpacing.smd,
        ),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.divider)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: colors.surface2,
              child: Text(
                ticker.displaySymbol,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: PulseSpacing.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    ticker.displaySymbol,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ticker.name,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).hintColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Sparkline(history: ticker.priceHistory, color: lineColor),
            const SizedBox(width: PulseSpacing.smd),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                PriceText(
                  usdAmount: ticker.price,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                ChangeTag(changePercent: ticker.changePercent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
