import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pusle_ticker/domain/models/connection_status.dart';
import 'package:pusle_ticker/domain/repositories/connectivity_repository.dart';
import 'package:pusle_ticker/domain/repositories/ticker_repository.dart';
import 'package:pusle_ticker/presentation/cubit/connection/connection_cubit.dart';

class _MockTickerRepository extends Mock implements TickerRepository {}

class _MockConnectivityRepository extends Mock
    implements ConnectivityRepository {}

void main() {
  late _MockTickerRepository tickerRepository;
  late _MockConnectivityRepository connectivityRepository;
  late StreamController<ConnectionStatus> socketStatusController;
  late StreamController<bool> connectivityController;

  setUp(() {
    tickerRepository = _MockTickerRepository();
    connectivityRepository = _MockConnectivityRepository();
    socketStatusController = StreamController<ConnectionStatus>.broadcast();
    connectivityController = StreamController<bool>.broadcast();

    when(() => tickerRepository.watchConnectionStatus())
        .thenAnswer((_) => socketStatusController.stream);
    when(() => tickerRepository.connect()).thenAnswer((_) async {});
    when(() => tickerRepository.reconnect()).thenAnswer((_) async {});
    when(() => connectivityRepository.hasInternet())
        .thenAnswer((_) async => true);
    when(() => connectivityRepository.watchHasInternet())
        .thenAnswer((_) => connectivityController.stream);
  });

  tearDown(() {
    socketStatusController.close();
    connectivityController.close();
  });

  blocTest<ConnectionCubit, ConnectionStatus>(
    'follows the socket through reconnecting then back to connected while online',
    build: () => ConnectionCubit(
      tickerRepository: tickerRepository,
      connectivityRepository: connectivityRepository,
    ),
    act: (cubit) async {
      await Future<void>.delayed(Duration.zero);
      socketStatusController.add(ConnectionStatus.connected);
      await Future<void>.delayed(Duration.zero);
      socketStatusController.add(ConnectionStatus.reconnecting);
      await Future<void>.delayed(Duration.zero);
      socketStatusController.add(ConnectionStatus.connected);
    },
    expect: () => [
      ConnectionStatus.connected,
      ConnectionStatus.reconnecting,
      ConnectionStatus.connected,
    ],
  );

  blocTest<ConnectionCubit, ConnectionStatus>(
    'reports offline when the device loses internet even if the socket still thinks it is connected',
    build: () => ConnectionCubit(
      tickerRepository: tickerRepository,
      connectivityRepository: connectivityRepository,
    ),
    act: (cubit) async {
      await Future<void>.delayed(Duration.zero);
      socketStatusController.add(ConnectionStatus.connected);
      await Future<void>.delayed(Duration.zero);
      connectivityController.add(false);
    },
    expect: () => [ConnectionStatus.connected, ConnectionStatus.offline],
  );

  blocTest<ConnectionCubit, ConnectionStatus>(
    'retry() delegates to the repository reconnect',
    build: () => ConnectionCubit(
      tickerRepository: tickerRepository,
      connectivityRepository: connectivityRepository,
    ),
    act: (cubit) => cubit.retry(),
    verify: (_) => verify(() => tickerRepository.reconnect()).called(1),
  );
}
