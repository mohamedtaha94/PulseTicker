import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pusle_ticker/core/theme/app_theme.dart';
import 'package:pusle_ticker/domain/models/ticker.dart';
import 'package:pusle_ticker/domain/repositories/fx_rate_repository.dart';
import 'package:pusle_ticker/domain/repositories/settings_repository.dart';
import 'package:pusle_ticker/presentation/cubit/currency/currency_cubit.dart';
import 'package:pusle_ticker/presentation/cubit/fx_rates/fx_rates_cubit.dart';
import 'package:pusle_ticker/presentation/widgets/ticker_row.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockFxRateRepository extends Mock implements FxRateRepository {}

void main() {
  const ticker = Ticker(
    binanceSymbol: 'btcusdt',
    displaySymbol: 'BTC',
    name: 'Bitcoin',
    price: 108450.32,
    changePercent: 2.14,
    priceHistory: [108000, 108200, 108450.32],
  );

  late _MockSettingsRepository settingsRepository;
  late _MockFxRateRepository fxRateRepository;

  setUp(() {
    settingsRepository = _MockSettingsRepository();
    when(() => settingsRepository.loadCurrency())
        .thenAnswer((_) async => 'USD');
    fxRateRepository = _MockFxRateRepository();
    when(() => fxRateRepository.getRates()).thenAnswer((_) async => const {});
  });

  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.dark,
    home: Scaffold(
      body: MultiBlocProvider(
        providers: [
          BlocProvider<CurrencyCubit>(
            create: (_) =>
                CurrencyCubit(settingsRepository: settingsRepository),
          ),
          BlocProvider<FxRatesCubit>(
            create: (_) => FxRatesCubit(fxRateRepository: fxRateRepository),
          ),
        ],
        child: child,
      ),
    ),
  );

  testWidgets('renders symbol, name, price and change', (tester) async {
    await tester.pumpWidget(wrap(TickerRow(ticker: ticker, onTap: () {})));

    expect(find.text('BTC'), findsAtLeastNWidgets(1));
    expect(find.text('Bitcoin'), findsOneWidget);
    expect(find.text(r'$108,450.32'), findsOneWidget);
    expect(find.text('+2.14%'), findsOneWidget);
  });

  testWidgets('invokes onTap when the row is tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      wrap(TickerRow(ticker: ticker, onTap: () => tapped = true)),
    );

    await tester.tap(find.byType(TickerRow));
    expect(tapped, isTrue);
  });
}
