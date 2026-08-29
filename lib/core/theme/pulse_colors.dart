import 'package:flutter/material.dart';

/// Semantic colors the design defines that don't map onto Material's
/// [ColorScheme] slots (rise/fall, tag fills, status dots, a secondary
/// surface tone). Exposed as a [ThemeExtension] so widgets read them via
/// `Theme.of(context).extension<PulseColors>()!` instead of hardcoding hex
/// values or threading a second theme object through the tree.
@immutable
class PulseColors extends ThemeExtension<PulseColors> {
  const PulseColors({
    required this.surface2,
    required this.divider,
    required this.rise,
    required this.fall,
    required this.riseTagBackground,
    required this.riseTagForeground,
    required this.fallTagBackground,
    required this.fallTagForeground,
    required this.statusLive,
    required this.statusReconnecting,
    required this.statusOffline,
  });

  final Color surface2;
  final Color divider;
  final Color rise;
  final Color fall;
  final Color riseTagBackground;
  final Color riseTagForeground;
  final Color fallTagBackground;
  final Color fallTagForeground;
  final Color statusLive;
  final Color statusReconnecting;
  final Color statusOffline;

  static const dark = PulseColors(
    surface2: Color(0xFF2D2B2A),
    divider: Color(0x1AF8F4F4),
    rise: Color(0xFF62C5EE),
    fall: Color(0xFFFF90B1),
    riseTagBackground: Color(0xFF0A303E),
    riseTagForeground: Color(0xFF99E0FF),
    fallTagBackground: Color(0xFF4B1528),
    fallTagForeground: Color(0xFFFFC0D0),
    statusLive: Color(0xFF62C5EE),
    statusReconnecting: Color(0xFFFF90B1),
    statusOffline: Color(0xFF7D7979),
  );

  static const light = PulseColors(
    surface2: Color(0xFFEAE7E7),
    divider: Color(0x1F201E1D),
    rise: Color(0xFF006786),
    fall: Color(0xFFAA0B56),
    riseTagBackground: Color(0xFFE9F8FF),
    riseTagForeground: Color(0xFF004961),
    fallTagBackground: Color(0xFFFFF1F4),
    fallTagForeground: Color(0xFF790E3D),
    statusLive: Color(0xFF0088B0),
    statusReconnecting: Color(0xFFD6006C),
    statusOffline: Color(0xFF9B9797),
  );

  Color forChange(bool isUp) => isUp ? rise : fall;

  Color tagBackgroundForChange(bool isUp) =>
      isUp ? riseTagBackground : fallTagBackground;

  Color tagForegroundForChange(bool isUp) =>
      isUp ? riseTagForeground : fallTagForeground;

  @override
  PulseColors copyWith({
    Color? surface2,
    Color? divider,
    Color? rise,
    Color? fall,
    Color? riseTagBackground,
    Color? riseTagForeground,
    Color? fallTagBackground,
    Color? fallTagForeground,
    Color? statusLive,
    Color? statusReconnecting,
    Color? statusOffline,
  }) {
    return PulseColors(
      surface2: surface2 ?? this.surface2,
      divider: divider ?? this.divider,
      rise: rise ?? this.rise,
      fall: fall ?? this.fall,
      riseTagBackground: riseTagBackground ?? this.riseTagBackground,
      riseTagForeground: riseTagForeground ?? this.riseTagForeground,
      fallTagBackground: fallTagBackground ?? this.fallTagBackground,
      fallTagForeground: fallTagForeground ?? this.fallTagForeground,
      statusLive: statusLive ?? this.statusLive,
      statusReconnecting: statusReconnecting ?? this.statusReconnecting,
      statusOffline: statusOffline ?? this.statusOffline,
    );
  }

  @override
  PulseColors lerp(ThemeExtension<PulseColors>? other, double t) {
    if (other is! PulseColors) return this;
    return PulseColors(
      surface2: Color.lerp(surface2, other.surface2, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      rise: Color.lerp(rise, other.rise, t)!,
      fall: Color.lerp(fall, other.fall, t)!,
      riseTagBackground: Color.lerp(
        riseTagBackground,
        other.riseTagBackground,
        t,
      )!,
      riseTagForeground: Color.lerp(
        riseTagForeground,
        other.riseTagForeground,
        t,
      )!,
      fallTagBackground: Color.lerp(
        fallTagBackground,
        other.fallTagBackground,
        t,
      )!,
      fallTagForeground: Color.lerp(
        fallTagForeground,
        other.fallTagForeground,
        t,
      )!,
      statusLive: Color.lerp(statusLive, other.statusLive, t)!,
      statusReconnecting: Color.lerp(
        statusReconnecting,
        other.statusReconnecting,
        t,
      )!,
      statusOffline: Color.lerp(statusOffline, other.statusOffline, t)!,
    );
  }
}
