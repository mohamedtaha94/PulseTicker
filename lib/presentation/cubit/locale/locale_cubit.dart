import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/settings_repository.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit({required SettingsRepository settingsRepository})
    : _settingsRepository = settingsRepository,
      super(const Locale('en')) {
    _loadPersisted();
  }

  final SettingsRepository _settingsRepository;

  Future<void> _loadPersisted() async {
    final locale = await _settingsRepository.loadLocale();
    emit(locale);
  }

  Future<void> changeLocale(Locale locale) async {
    emit(locale);
    await _settingsRepository.saveLocale(locale);
  }
}
