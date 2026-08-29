import 'package:flutter/material.dart';

/// Prices/percentages stay left-to-right even inside an RTL layout —
/// mirrors the design's `direction:ltr;unicode-bidi:isolate` on numeric
/// values so "+2.14%" doesn't get its sign mirrored to the wrong side.
class LtrNumber extends StatelessWidget {
  const LtrNumber(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(text, style: style),
    );
  }
}
