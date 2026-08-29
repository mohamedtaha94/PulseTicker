import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'pulse_colors.dart';
import 'pulse_spacing.dart';

/// Builds the app's [ThemeData] from the design's tokens. This is the only
/// place hex values and the design's type scale are translated into
/// Flutter — screens consume `Theme.of(context)` and
/// `Theme.of(context).extension<PulseColors>()`, never raw colors.
class AppTheme {
  const AppTheme._();

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    background: const Color(0xFF161514),
    surface: const Color(0xFF232120),
    onSurface: const Color(0xFFF8F4F4),
    onSurfaceMuted: const Color(0xFFA8A3A3),
    accent: const Color(0xFF62C5EE),
    pulseColors: PulseColors.dark,
  );

  static ThemeData get light => _build(
    brightness: Brightness.light,
    background: const Color(0xFFF3F2F2),
    surface: const Color(0xFFFFFFFF),
    onSurface: const Color(0xFF201E1D),
    onSurfaceMuted: const Color(0xFF7D7979),
    accent: const Color(0xFF0088B0),
    pulseColors: PulseColors.light,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color onSurface,
    required Color onSurfaceMuted,
    required Color accent,
    required PulseColors pulseColors,
  }) {
    final textTheme = GoogleFonts.sourceSerif4TextTheme(
      brightness == Brightness.dark
          ? ThemeData.dark().textTheme
          : ThemeData.light().textTheme,
    ).apply(bodyColor: onSurface, displayColor: onSurface);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: background,
      secondary: pulseColors.fall,
      onSecondary: background,
      error: pulseColors.fall,
      onError: background,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: pulseColors.surface2,
      outline: pulseColors.divider,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      colorScheme: colorScheme,
      textTheme: textTheme,
      dividerColor: pulseColors.divider,
      extensions: [pulseColors],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: accent,
        unselectedItemColor: onSurfaceMuted,
        type: BottomNavigationBarType.fixed,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PulseRadii.md),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: PulseSpacing.smd,
          vertical: PulseSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PulseRadii.md),
          borderSide: BorderSide(color: pulseColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PulseRadii.md),
          borderSide: BorderSide(color: pulseColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PulseRadii.md),
          borderSide: BorderSide(color: accent),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: background,
          textStyle: GoogleFonts.sourceSerif4(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: PulseSpacing.xl,
            vertical: PulseSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PulseRadii.md),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? accent
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? background : onSurface,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PulseRadii.md),
            ),
          ),
        ),
      ),
    );
  }
}
