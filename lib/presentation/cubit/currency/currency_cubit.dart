import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/settings_repository.dart';

class CurrencyCubit extends Cubit<String> {
  CurrencyCubit({required SettingsRepository settingsRepository})
    : _settingsRepository = settingsRepository,
      super('USD') {
    _loadPersisted();
  }

  final SettingsRepository _settingsRepository;

  Future<void> _loadPersisted() async {
    emit(await _settingsRepository.loadCurrency());
  }

  Future<void> changeCurrency(String currencyCode) async {
    emit(currencyCode);
    await _settingsRepository.saveCurrency(currencyCode);
  }
}
