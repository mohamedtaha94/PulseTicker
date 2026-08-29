import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'domain/repositories/ticker_repository.dart';
import 'l10n/generated/app_localizations.dart';
import 'presentation/cubit/alerts/alerts_cubit.dart';
import 'presentation/cubit/connection/connection_cubit.dart';
import 'presentation/cubit/currency/currency_cubit.dart';
import 'presentation/cubit/fx_rates/fx_rates_cubit.dart';
import 'presentation/cubit/locale/locale_cubit.dart';
import 'presentation/cubit/theme/theme_cubit.dart';
import 'presentation/cubit/ticker_list/ticker_list_cubit.dart';
import 'presentation/screens/root_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const PulseTickerApp());
}

class PulseTickerApp extends StatelessWidget {
  const PulseTickerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<ConnectionCubit>()),
        BlocProvider.value(value: getIt<TickerListCubit>()),
        BlocProvider.value(value: getIt<AlertsCubit>()),
        BlocProvider.value(value: getIt<ThemeCubit>()),
        BlocProvider.value(value: getIt<LocaleCubit>()),
        BlocProvider.value(value: getIt<CurrencyCubit>()),
        BlocProvider.value(value: getIt<FxRatesCubit>()),
      ],
      child: const _AppLifecycleAware(child: _MaterialAppShell()),
    );
  }
}

/// Pauses/resumes the socket connection when the app is backgrounded and
/// foregrounded, so the connection isn't kept alive (and draining battery)
/// while the user isn't looking at it.
class _AppLifecycleAware extends StatefulWidget {
  const _AppLifecycleAware({required this.child});

  final Widget child;

  @override
  State<_AppLifecycleAware> createState() => _AppLifecycleAwareState();
}

class _AppLifecycleAwareState extends State<_AppLifecycleAware>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final tickerRepository = getIt<TickerRepository>();
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        tickerRepository.pause();
      case AppLifecycleState.resumed:
        tickerRepository.resume();
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _MaterialAppShell extends StatelessWidget {
  const _MaterialAppShell();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) => BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) => MaterialApp(
          onGenerateTitle: (context) =>
              AppLocalizations.of(context)?.appTitle ?? 'PulseTicker',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RootShell(),
        ),
      ),
    );
  }
}
