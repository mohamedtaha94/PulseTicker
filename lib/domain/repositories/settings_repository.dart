import 'package:flutter/material.dart';

/// Persists user preferences that need to survive app restarts:
/// theme mode, locale and display currency.
abstract interface class SettingsRepository {
  Future<ThemeMode> loadThemeMode();

  Future<void> saveThemeMode(ThemeMode mode);

  Future<Locale> loadLocale();

  Future<void> saveLocale(Locale locale);

  Future<String> loadCurrency();

  Future<void> saveCurrency(String currencyCode);
}
