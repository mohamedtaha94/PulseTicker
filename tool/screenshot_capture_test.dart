// Deliberately outside test/: this is a one-off dev tool for regenerating
// the README/store screenshots, not a suite `flutter test` should run for
// every clone. Run explicitly with
// `flutter test tool/screenshot_capture_test.dart` after any visual change;
// it renders the ticker list against seeded sample data (no live socket)
// and saves PNGs to screenshots/.
//
// The capture itself must run inside `tester.runAsync` — RenderRepaintBoundary
// .toImage() does real (non-fake-clock) rasterization work, which never
// resolves if awaited directly inside a normal testWidgets body (its zone
// only advances on synthetic time). That — not a stray repeating animation —
// is what previously made this hang indefinitely; it never belonged under
// test/ regardless, since a screenshot generator isn't a correctness check.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pusle_ticker/core/di/injection.dart';
import 'package:pusle_ticker/core/theme/app_theme.dart';
import 'package:pusle_ticker/domain/models/connection_status.dart';
import 'package:pusle_ticker/domain/models/order_book_row.dart';
import 'package:pusle_ticker/domain/models/ticker.dart';
import 'package:pusle_ticker/domain/repositories/connectivity_repository.dart';
import 'package:pusle_ticker/domain/repositories/settings_repository.dart';
import 'package:pusle_ticker/domain/repositories/ticker_repository.dart';
import 'package:pusle_ticker/l10n/generated/app_localizations.dart';
import 'package:pusle_ticker/presentation/cubit/connection/connection_cubit.dart';
import 'package:pusle_ticker/presentation/cubit/currency/currency_cubit.dart';
import 'package:pusle_ticker/presentation/cubit/ticker_list/ticker_list_cubit.dart';
import 'package:pusle_ticker/presentation/screens/ticker_list_screen.dart';

class _FakeTickerRepository extends Fake implements TickerRepository {
  final List<Ticker> tickers = _sampleTickers();

  @override
  Stream<List<Ticker>> watchTickers() => Stream.value(tickers);

  @override
  Stream<ConnectionStatus> watchConnectionStatus() => Stream.value(ConnectionStatus.connected);

  @override
  Stream<OrderBook> watchOrderBook(String displaySymbol) => Stream.value(OrderBook.empty);

  @override
  List<Ticker> get lastKnownTickers => tickers;

  @override
  Future<void> connect() async {}
}

class _FakeConnectivityRepository extends Fake implements ConnectivityRepository {
  @override
  Stream<bool> watchHasInternet() => Stream.value(true);

  @override
  Future<bool> hasInternet() async => true;
}

class _FakeSettingsRepository extends Fake implements SettingsRepository {
  @override
  Future<String> loadCurrency() async => 'USD';
}

List<Ticker> _sampleTickers() {
  final seeds = [
    ('BTC', 'Bitcoin', 108450.32, 2.14),
    ('ETH', 'Ethereum', 4118.67, -1.32),
    ('SOL', 'Solana', 214.91, 5.87),
    ('BNB', 'BNB', 712.44, 0.41),
    ('XRP', 'XRP', 2.347, -3.05),
    ('ADA', 'Cardano', 0.684, 1.76),
    ('DOGE', 'Dogecoin', 0.312, -0.92),
    ('AVAX', 'Avalanche', 38.52, 4.23),
  ];
  return [
    for (final (symbol, name, price, change) in seeds)
      Ticker(
        binanceSymbol: '${symbol.toLowerCase()}usdt',
        displaySymbol: symbol,
        name: name,
        price: price,
        changePercent: change,
        priceHistory: _wave(price, change),
      ),
  ];
}

List<double> _wave(double base, double change) {
  final start = base / (1 + change / 100);
  return List<double>.generate(20, (i) {
    final t = i / 19;
    return start + (base - start) * t + (i.isEven ? base * 0.002 : -base * 0.002);
  });
}

Future<void> _capture(WidgetTester tester, String fileName) async {
  // Bounded pumps rather than pumpAndSettle: this screen has no animation
  // that's expected to still be running once the seeded data has rendered,
  // so waiting for "settled" isn't necessary and risks hanging on any
  // incidental timer (plugin channels, etc.) in the test harness.
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  final element = find.byType(RepaintBoundary).evaluate().first;
  final boundary = element.renderObject! as RenderRepaintBoundary;
  // Real rasterization — must happen outside the fake-clock test zone, or
  // it never completes. See the file-level comment.
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2.0);
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    final dir = Directory('screenshots')..createSync(recursive: true);
    File('${dir.path}/$fileName').writeAsBytesSync(bytes.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() {
    // Avoid a real network fetch to Google Fonts during tests; fall back to
    // the platform default font so pumpAndSettle can't hang on it.
    GoogleFonts.config.allowRuntimeFetching = false;
    getIt.registerLazySingleton<TickerRepository>(_FakeTickerRepository.new);
    getIt.registerLazySingleton<ConnectivityRepository>(_FakeConnectivityRepository.new);
    getIt.registerLazySingleton<ConnectionCubit>(
      () => ConnectionCubit(
        tickerRepository: getIt(),
        connectivityRepository: getIt(),
      ),
    );
    getIt.registerLazySingleton<TickerListCubit>(
      () => TickerListCubit(tickerRepository: getIt()),
    );
    getIt.registerLazySingleton<CurrencyCubit>(
      () => CurrencyCubit(settingsRepository: _FakeSettingsRepository()),
    );
  });

  Widget shell({required ThemeData theme, required Locale locale}) {
    return RepaintBoundary(
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: getIt<ConnectionCubit>()),
          BlocProvider.value(value: getIt<TickerListCubit>()),
          BlocProvider.value(value: getIt<CurrencyCubit>()),
        ],
        child: MaterialApp(
          theme: theme,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TickerListScreen(),
        ),
      ),
    );
  }

  testWidgets('capture ticker list — dark, EN', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(shell(theme: AppTheme.dark, locale: const Locale('en')));
    await _capture(tester, 'ticker_list_dark_en.png');
  });

  testWidgets('capture ticker list — light, EN', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(shell(theme: AppTheme.light, locale: const Locale('en')));
    await _capture(tester, 'ticker_list_light_en.png');
  });

  testWidgets('capture ticker list — dark, AR (RTL)', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(shell(theme: AppTheme.dark, locale: const Locale('ar')));
    await _capture(tester, 'ticker_list_dark_ar.png');
  });

  testWidgets('capture ticker list — light, AR (RTL)', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(shell(theme: AppTheme.light, locale: const Locale('ar')));
    await _capture(tester, 'ticker_list_light_ar.png');
  });
}
