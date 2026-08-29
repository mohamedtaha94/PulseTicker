import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/settings_repository.dart';

/// Persisted theme preference. Uses [ThemeMode] directly as state — Flutter
/// already models light/dark/system as a clean three-value type, so
/// wrapping it would just be indirection.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required SettingsRepository settingsRepository})
    : _settingsRepository = settingsRepository,
      super(ThemeMode.dark) {
    _loadPersisted();
  }

  final SettingsRepository _settingsRepository;

  Future<void> _loadPersisted() async {
    final mode = await _settingsRepository.loadThemeMode();
    emit(mode);
  }

  Future<void> changeTheme(ThemeMode mode) async {
    emit(mode);
    await _settingsRepository.saveThemeMode(mode);
  }
}
