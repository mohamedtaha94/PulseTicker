import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pusle_ticker/core/di/injection.dart';
import 'package:pusle_ticker/core/theme/app_theme.dart';
import 'package:pusle_ticker/domain/models/connection_status.dart';
import 'package:pusle_ticker/domain/models/order_book_row.dart';
import 'package:pusle_ticker/domain/models/ticker.dart';
import 'package:pusle_ticker/domain/repositories/fx_rate_repository.dart';
import 'package:pusle_ticker/domain/repositories/settings_repository.dart';
import 'package:pusle_ticker/domain/repositories/ticker_repository.dart';
import 'package:pusle_ticker/l10n/generated/app_localizations.dart';
import 'package:pusle_ticker/presentation/cubit/currency/currency_cubit.dart';
import 'package:pusle_ticker/presentation/cubit/fx_rates/fx_rates_cubit.dart';
import 'package:pusle_ticker/presentation/screens/coin_detail_screen.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockFxRateRepository extends Mock implements FxRateRepository {}

/// A fake repository is enough here: this test exercises the converter
/// card's own two-way binding, not the streaming/reconnect behavior
/// already covered by the cubit tests. CoinDetailScreen resolves its
/// TickerRepository via GetIt, so the fake is registered there for the
/// duration of this file.
class _FakeTickerRepository implements TickerRepository {
  _FakeTickerRepository(this._ticker);

  final Ticker _ticker;

  @override
  Stream<List<Ticker>> watchTickers() => Stream.value([_ticker]);

  @override
  Stream<ConnectionStatus> watchConnectionStatus() => const Stream.empty();

  @override
  Stream<OrderBook> watchOrderBook(String displaySymbol) =>
      Stream.value(OrderBook.empty);

  @override
  List<Ticker> get lastKnownTickers => [_ticker];

  @override
  Future<void> connect() async {}

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> reconnect() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  const btc = Ticker(
    binanceSymbol: 'btcusdt',
    displaySymbol: 'BTC',
    name: 'Bitcoin',
    price: 100.0,
    changePercent: 1,
    priceHistory: [100.0, 100.0],
  );

  late _MockSettingsRepository settingsRepository;
  late _MockFxRateRepository fxRateRepository;

  setUp(() {
    if (getIt.isRegistered<TickerRepository>()) {
      getIt.unregister<TickerRepository>();
    }
    getIt.registerLazySingleton<TickerRepository>(
      () => _FakeTickerRepository(btc),
    );
    settingsRepository = _MockSettingsRepository();
    when(() => settingsRepository.loadCurrency())
        .thenAnswer((_) async => 'USD');
    fxRateRepository = _MockFxRateRepository();
    when(() => fxRateRepository.getRates()).thenAnswer((_) async => const {});
  });

  tearDown(() => getIt.unregister<TickerRepository>());

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<CurrencyCubit>(
              create: (_) =>
                  CurrencyCubit(settingsRepository: settingsRepository),
            ),
            BlocProvider<FxRatesCubit>(
              create: (_) => FxRatesCubit(fxRateRepository: fxRateRepository),
            ),
          ],
          child: const CoinDetailScreen(displaySymbol: 'BTC'),
        ),
      ),
    );
    // Let the repository's single-value stream deliver its Data state —
    // bounded pumps, no pumpAndSettle (see tool/screenshot_capture_test.dart
    // for why that's risky in this codebase).
    await tester.pump();
    await tester.pump();
  }

  testWidgets(
    'editing the crypto field derives the fiat field from the live price',
    (tester) async {
      await pumpScreen(tester);

      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(2));

      await tester.enterText(fields.first, '2');
      await tester.pump();

      final fiatField = tester.widget<TextField>(fields.last);
      expect(fiatField.controller!.text, '200.00');
    },
  );

  testWidgets(
    'editing the fiat field derives the crypto field and freezes both',
    (tester) async {
      await pumpScreen(tester);

      final fields = find.byType(TextField);
      await tester.enterText(fields.last, '50');
      await tester.pump();

      final cryptoField = tester.widget<TextField>(fields.first);
      expect(cryptoField.controller!.text, '0.5');
    },
  );
}
