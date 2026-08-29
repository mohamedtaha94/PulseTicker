import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/ticker.dart';
import '../../../domain/repositories/ticker_repository.dart';
import 'ticker_list_state.dart';

/// Subscribes to the repository's ticker stream and maps it onto the
/// Loading/Data/Empty/Error state machine. Formatting/business rules live
/// in the widgets' pure helpers (PriceFormatter, ChartMath) — this cubit
/// only decides *which* state to be in.
class TickerListCubit extends Cubit<TickerListState> {
  TickerListCubit({required TickerRepository tickerRepository})
    : _tickerRepository = tickerRepository,
      super(const TickerListLoading()) {
    _init();
  }

  final TickerRepository _tickerRepository;
  StreamSubscription<List<Ticker>>? _subscription;

  void _init() {
    final cached = _tickerRepository.lastKnownTickers
        .where((t) => t.price > 0)
        .toList();
    if (cached.isNotEmpty) {
      emit(TickerListData(cached));
    }
    _subscription = _tickerRepository.watchTickers().listen((tickers) {
      final withPrices = tickers.where((t) => t.price > 0).toList();
      emit(
        withPrices.isEmpty
            ? const TickerListEmpty()
            : TickerListData(withPrices),
      );
    }, onError: (Object error) => emit(TickerListError(error.toString())));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
