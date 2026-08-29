import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pusle_ticker/domain/models/ticker.dart';
import 'package:pusle_ticker/domain/repositories/ticker_repository.dart';
import 'package:pusle_ticker/presentation/cubit/ticker_list/ticker_list_cubit.dart';
import 'package:pusle_ticker/presentation/cubit/ticker_list/ticker_list_state.dart';

class _MockTickerRepository extends Mock implements TickerRepository {}

Ticker _ticker(String symbol, double price) => Ticker(
  binanceSymbol: '${symbol.toLowerCase()}usdt',
  displaySymbol: symbol,
  name: symbol,
  price: price,
  changePercent: 1,
  priceHistory: [price],
);

void main() {
  late _MockTickerRepository repository;
  late StreamController<List<Ticker>> tickersController;

  setUp(() {
    repository = _MockTickerRepository();
    tickersController = StreamController<List<Ticker>>.broadcast();
    when(() => repository.watchTickers())
        .thenAnswer((_) => tickersController.stream);
    when(() => repository.lastKnownTickers).thenReturn(const []);
  });

  tearDown(() => tickersController.close());

  blocTest<TickerListCubit, TickerListState>(
    'starts in Loading when there is no cached snapshot',
    build: () => TickerListCubit(tickerRepository: repository),
    verify: (cubit) => expect(cubit.state, isA<TickerListLoading>()),
  );

  blocTest<TickerListCubit, TickerListState>(
    'seeds Data immediately from a cached snapshot',
    setUp: () =>
        when(() => repository.lastKnownTickers)
            .thenReturn([_ticker('BTC', 100000)]),
    build: () => TickerListCubit(tickerRepository: repository),
    verify: (cubit) {
      final state = cubit.state;
      expect(state, isA<TickerListData>());
      expect((state as TickerListData).tickers.single.displaySymbol, 'BTC');
    },
  );

  blocTest<TickerListCubit, TickerListState>(
    'emits Data when the stream produces priced tickers',
    build: () => TickerListCubit(tickerRepository: repository),
    act: (cubit) =>
        tickersController.add([_ticker('BTC', 100000), _ticker('ETH', 4000)]),
    expect: () => [isA<TickerListData>()],
  );

  blocTest<TickerListCubit, TickerListState>(
    'emits Empty when the stream produces only zero-priced placeholders',
    build: () => TickerListCubit(tickerRepository: repository),
    act: (cubit) => tickersController.add([_ticker('BTC', 0)]),
    expect: () => [isA<TickerListEmpty>()],
  );

  blocTest<TickerListCubit, TickerListState>(
    'emits Error when the stream throws',
    build: () => TickerListCubit(tickerRepository: repository),
    act: (cubit) => tickersController.addError(Exception('boom')),
    expect: () => [isA<TickerListError>()],
  );
}
