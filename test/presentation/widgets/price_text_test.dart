import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pusle_ticker/domain/repositories/fx_rate_repository.dart';
import 'package:pusle_ticker/domain/repositories/settings_repository.dart';
import 'package:pusle_ticker/presentation/cubit/currency/currency_cubit.dart';
import 'package:pusle_ticker/presentation/cubit/fx_rates/fx_rates_cubit.dart';
import 'package:pusle_ticker/presentation/widgets/price_text.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockFxRateRepository extends Mock implements FxRateRepository {}

void main() {
  testWidgets('a currency change immediately re-renders the converted price', (
    tester,
  ) async {
    final settingsRepository = _MockSettingsRepository();
    when(settingsRepository.loadCurrency).thenAnswer((_) async => 'USD');
    when(() => settingsRepository.saveCurrency(any())).thenAnswer((_) async {});
    final fxRateRepository = _MockFxRateRepository();
    when(fxRateRepository.getRates).thenAnswer((_) async => {'EUR': 0.5});

    final currencyCubit = CurrencyCubit(settingsRepository: settingsRepository);
    final fxRatesCubit = FxRatesCubit(fxRateRepository: fxRateRepository);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<CurrencyCubit>.value(value: currencyCubit),
            BlocProvider<FxRatesCubit>.value(value: fxRatesCubit),
          ],
          child: const Scaffold(body: PriceText(usdAmount: 100)),
        ),
      ),
    );
    // Let both cubits' async loads (loadCurrency/getRates) resolve.
    await tester.pump();
    await tester.pump();

    expect(find.text(r'$100.00'), findsOneWidget);

    await currencyCubit.changeCurrency('EUR');
    await tester.pump();

    expect(find.text('€50.00'), findsOneWidget);
    expect(find.text(r'$100.00'), findsNothing);
  });
}
