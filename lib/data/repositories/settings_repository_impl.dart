import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/settings_repository.dart';

class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository(this._prefs);

  static const String _themeModeKey = 'settings.themeMode';
  static const String _localeKey = 'settings.locale';
  static const String _currencyKey = 'settings.currency';

  final SharedPreferences _prefs;

  @override
  Future<ThemeMode> loadThemeMode() async {
    final stored = _prefs.getString(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == stored,
      orElse: () => ThemeMode.dark,
    );
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeModeKey, mode.name);

  @override
  Future<Locale> loadLocale() async {
    final stored = _prefs.getString(_localeKey);
    return Locale(stored ?? 'en');
  }

  @override
  Future<void> saveLocale(Locale locale) =>
      _prefs.setString(_localeKey, locale.languageCode);

  @override
  Future<String> loadCurrency() async =>
      _prefs.getString(_currencyKey) ?? 'USD';

  @override
  Future<void> saveCurrency(String currencyCode) =>
      _prefs.setString(_currencyKey, currencyCode);
}
