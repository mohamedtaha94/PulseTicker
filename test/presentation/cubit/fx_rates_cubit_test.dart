import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pusle_ticker/domain/repositories/fx_rate_repository.dart';
import 'package:pusle_ticker/presentation/cubit/fx_rates/fx_rates_cubit.dart';

class _MockFxRateRepository extends Mock implements FxRateRepository {}

void main() {
  late _MockFxRateRepository repository;

  setUp(() => repository = _MockFxRateRepository());

  blocTest<FxRatesCubit, Map<String, double>>(
    'loads rates on construction',
    setUp: () =>
        when(() => repository.getRates())
            .thenAnswer((_) async => {'EUR': 0.86}),
    build: () => FxRatesCubit(fxRateRepository: repository),
    expect: () => [
      {'EUR': 0.86},
    ],
  );

  blocTest<FxRatesCubit, Map<String, double>>(
    'starts empty (no conversion) when the repository has nothing yet',
    setUp: () => when(() => repository.getRates()).thenAnswer((_) async => {}),
    build: () => FxRatesCubit(fxRateRepository: repository),
    expect: () => <Map<String, double>>[{}],
  );

  blocTest<FxRatesCubit, Map<String, double>>(
    'refresh() re-fetches and emits the latest rates',
    setUp: () =>
        when(() => repository.getRates())
            .thenAnswer((_) async => {'GBP': 0.74}),
    build: () => FxRatesCubit(fxRateRepository: repository),
    act: (cubit) => cubit.refresh(),
    skip: 1,
    expect: () => [
      {'GBP': 0.74},
    ],
  );
}
