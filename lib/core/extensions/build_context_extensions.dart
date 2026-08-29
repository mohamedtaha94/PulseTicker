import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/pulse_colors.dart';

extension BuildContextX on BuildContext {
  PulseColors get pulseColors => Theme.of(this).extension<PulseColors>()!;

  AppLocalizations get l10n => AppLocalizations.of(this)!;

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
