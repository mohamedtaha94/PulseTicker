import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/fx_rate_repository.dart';

/// Exposes the current USD-based FX rate map. State is a plain
/// `Map<String, double>` (empty until the first fetch resolves, or if
/// there's neither a fresh fetch nor a cache) rather than a Loading/Data/
/// Empty/Error wrapper: an empty map already *is* the correct "no
/// conversion available yet, show raw USD values" signal for every
/// display site via [CurrencyMath.convertFromUsd] — there's no separate
/// error state a price display would render differently.
class FxRatesCubit extends Cubit<Map<String, double>> {
  FxRatesCubit({required FxRateRepository fxRateRepository})
    : _fxRateRepository = fxRateRepository,
      super(const {}) {
    _loadRates();
  }

  final FxRateRepository _fxRateRepository;

  Future<void> _loadRates() async {
    final rates = await _fxRateRepository.getRates();
    if (!isClosed) emit(rates);
  }

  Future<void> refresh() => _loadRates();
}
