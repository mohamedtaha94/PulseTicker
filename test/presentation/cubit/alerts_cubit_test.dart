import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pusle_ticker/domain/models/price_alert.dart';
import 'package:pusle_ticker/domain/models/ticker.dart';
import 'package:pusle_ticker/domain/repositories/alerts_repository.dart';
import 'package:pusle_ticker/domain/repositories/ticker_repository.dart';
import 'package:pusle_ticker/presentation/cubit/alerts/alerts_cubit.dart';
import 'package:pusle_ticker/presentation/cubit/alerts/alerts_state.dart';
import 'package:pusle_ticker/presentation/notifications/alert_notifier.dart';

class _MockAlertsRepository extends Mock implements AlertsRepository {}

class _MockTickerRepository extends Mock implements TickerRepository {}

class _MockAlertNotifier extends Mock implements AlertNotifier {}

class _FakePriceAlert extends Fake implements PriceAlert {}

Ticker _ticker(String symbol, double price) => Ticker(
  binanceSymbol: '${symbol.toLowerCase()}usdt',
  displaySymbol: symbol,
  name: symbol,
  price: price,
  changePercent: 1,
  priceHistory: [price],
);

void main() {
  setUpAll(() => registerFallbackValue(_FakePriceAlert()));

  late _MockAlertsRepository alertsRepository;
  late _MockTickerRepository tickerRepository;
  late _MockAlertNotifier notifier;
  late StreamController<List<Ticker>> tickersController;

  setUp(() {
    alertsRepository = _MockAlertsRepository();
    tickerRepository = _MockTickerRepository();
    notifier = _MockAlertNotifier();
    tickersController = StreamController<List<Ticker>>.broadcast();

    when(() => alertsRepository.loadAlerts()).thenAnswer((_) async => const []);
    when(() => alertsRepository.saveAlert(any())).thenAnswer((_) async {});
    when(() => alertsRepository.deleteAlert(any())).thenAnswer((_) async {});
    when(() => tickerRepository.watchTickers())
        .thenAnswer((_) => tickersController.stream);
    when(
      () => notifier.showAlertTriggered(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() => tickersController.close());

  AlertsCubit buildCubit() => AlertsCubit(
    alertsRepository: alertsRepository,
    tickerRepository: tickerRepository,
    notifier: notifier,
  );

  blocTest<AlertsCubit, AlertsState>(
    'starts Empty when there are no saved alerts',
    build: buildCubit,
    expect: () => [isA<AlertsEmpty>()],
  );

  blocTest<AlertsCubit, AlertsState>(
    'saveAlert persists and emits Data',
    build: buildCubit,
    act: (cubit) => cubit.saveAlert(
      coinSymbol: 'BTC',
      direction: AlertDirection.above,
      threshold: 100000,
    ),
    skip: 1,
    expect: () => [
      isA<AlertsData>().having(
        (s) => s.alerts.single.coinSymbol,
        'coinSymbol',
        'BTC',
      ),
    ],
    verify: (_) => verify(() => alertsRepository.saveAlert(any())).called(1),
  );

  blocTest<AlertsCubit, AlertsState>(
    'deleteAlert removes the alert and falls back to Empty',
    setUp: () => when(() => alertsRepository.loadAlerts()).thenAnswer(
      (_) async => const [
        PriceAlert(
          id: '1',
          coinSymbol: 'BTC',
          direction: AlertDirection.above,
          threshold: 100000,
        ),
      ],
    ),
    build: buildCubit,
    act: (cubit) => cubit.deleteAlert('1'),
    skip: 1,
    expect: () => [isA<AlertsEmpty>()],
  );

  blocTest<AlertsCubit, AlertsState>(
    'fires a notification and latches "triggered" the first time a threshold is crossed',
    setUp: () => when(() => alertsRepository.loadAlerts()).thenAnswer(
      (_) async => const [
        PriceAlert(
          id: '1',
          coinSymbol: 'BTC',
          direction: AlertDirection.above,
          threshold: 100000,
        ),
      ],
    ),
    build: buildCubit,
    act: (cubit) async {
      await Future<void>.delayed(Duration.zero);
      tickersController.add([_ticker('BTC', 100500)]);
      await Future<void>.delayed(Duration.zero);
      // A second tick past the threshold must not fire a second notification.
      tickersController.add([_ticker('BTC', 101000)]);
    },
    skip: 1,
    expect: () => [
      isA<AlertsData>().having(
        (s) => s.alerts.single.triggered,
        'triggered',
        isTrue,
      ),
    ],
    verify: (_) => verify(
      () => notifier.showAlertTriggered(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
      ),
    ).called(1),
  );
}
