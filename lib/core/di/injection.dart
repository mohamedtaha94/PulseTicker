import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/binance_websocket_data_source.dart';
import '../../data/datasources/fx_rate_remote_data_source.dart';
import '../../data/datasources/local_fx_rate_cache_data_source.dart';
import '../../data/datasources/local_ticker_cache_data_source.dart';
import '../../data/repositories/alerts_repository_impl.dart';
import '../../data/repositories/connectivity_repository_impl.dart';
import '../../data/repositories/fx_rate_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/repositories/ticker_repository_impl.dart';
import '../../domain/repositories/alerts_repository.dart';
import '../../domain/repositories/connectivity_repository.dart';
import '../../domain/repositories/fx_rate_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/ticker_repository.dart';
import '../../presentation/cubit/alerts/alerts_cubit.dart';
import '../../presentation/cubit/connection/connection_cubit.dart';
import '../../presentation/cubit/currency/currency_cubit.dart';
import '../../presentation/cubit/fx_rates/fx_rates_cubit.dart';
import '../../presentation/cubit/locale/locale_cubit.dart';
import '../../presentation/cubit/theme/theme_cubit.dart';
import '../../presentation/cubit/ticker_list/ticker_list_cubit.dart';
import '../../presentation/notifications/alert_notifier.dart';

final GetIt getIt = GetIt.instance;

/// Wires every abstraction to its concrete implementation. Called once from
/// `main()` before `runApp`. Kept as one flat function (rather than a
/// module-per-feature framework) since the dependency graph here is small
/// and a second layer of indirection wouldn't earn its keep.
Future<void> setupDependencies() async {
  await Hive.initFlutter();
  final tickerCacheBox = await Hive.openBox<dynamic>(
    HiveTickerCacheDataSource.boxName,
  );
  final alertsBox = await Hive.openBox<dynamic>(HiveAlertsRepository.boxName);
  final fxRateCacheBox = await Hive.openBox<dynamic>(
    HiveFxRateCacheDataSource.boxName,
  );
  final sharedPrefs = await SharedPreferences.getInstance();

  getIt
    ..registerLazySingleton<Connectivity>(Connectivity.new)
    ..registerLazySingleton<ConnectivityRepository>(
      () => ConnectivityRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<LocalTickerCacheDataSource>(
      () => HiveTickerCacheDataSource(tickerCacheBox),
    )
    ..registerLazySingleton<TickerRepository>(
      () => TickerRepositoryImpl(
        tickerSocket: WebSocketChannelDataSource(),
        depthSocket: WebSocketChannelDataSource(),
        cache: getIt(),
      ),
    )
    ..registerLazySingleton<AlertsRepository>(
      () => HiveAlertsRepository(alertsBox),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SharedPrefsSettingsRepository(sharedPrefs),
    )
    ..registerLazySingleton<http.Client>(http.Client.new)
    ..registerLazySingleton<FxRateRemoteDataSource>(
      () => HttpFxRateRemoteDataSource(getIt()),
    )
    ..registerLazySingleton<LocalFxRateCacheDataSource>(
      () => HiveFxRateCacheDataSource(fxRateCacheBox),
    )
    ..registerLazySingleton<FxRateRepository>(
      () => FxRateRepositoryImpl(remote: getIt(), cache: getIt()),
    )
    ..registerLazySingleton<FlutterLocalNotificationsPlugin>(
      FlutterLocalNotificationsPlugin.new,
    )
    ..registerLazySingleton<AlertNotifier>(() => AlertNotifier(getIt()))
    ..registerLazySingleton<ConnectionCubit>(
      () => ConnectionCubit(
        tickerRepository: getIt(),
        connectivityRepository: getIt(),
      ),
    )
    ..registerLazySingleton<TickerListCubit>(
      () => TickerListCubit(tickerRepository: getIt()),
    )
    ..registerLazySingleton<AlertsCubit>(
      () => AlertsCubit(
        alertsRepository: getIt(),
        tickerRepository: getIt(),
        notifier: getIt(),
      ),
    )
    ..registerLazySingleton<ThemeCubit>(
      () => ThemeCubit(settingsRepository: getIt()),
    )
    ..registerLazySingleton<LocaleCubit>(
      () => LocaleCubit(settingsRepository: getIt()),
    )
    ..registerLazySingleton<CurrencyCubit>(
      () => CurrencyCubit(settingsRepository: getIt()),
    )
    ..registerLazySingleton<FxRatesCubit>(
      () => FxRatesCubit(fxRateRepository: getIt()),
    );

  await getIt<AlertNotifier>().initialize();
}
