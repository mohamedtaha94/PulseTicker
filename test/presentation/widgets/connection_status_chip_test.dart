import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pusle_ticker/core/theme/app_theme.dart';
import 'package:pusle_ticker/domain/models/connection_status.dart';
import 'package:pusle_ticker/l10n/generated/app_localizations.dart';
import 'package:pusle_ticker/presentation/cubit/connection/connection_cubit.dart';
import 'package:pusle_ticker/presentation/widgets/connection_status_chip.dart';

class _FakeConnectionCubit extends Cubit<ConnectionStatus>
    implements ConnectionCubit {
  _FakeConnectionCubit(super.initialState);

  @override
  Future<void> retry() async {}
}

void main() {
  Widget wrap(ConnectionStatus status) => MaterialApp(
    theme: AppTheme.dark,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: BlocProvider<ConnectionCubit>.value(
        value: _FakeConnectionCubit(status),
        child: const ConnectionStatusChip(),
      ),
    ),
  );

  testWidgets('shows the Live label when connected', (tester) async {
    await tester.pumpWidget(wrap(ConnectionStatus.connected));
    expect(find.text('Live'), findsOneWidget);
  });

  testWidgets('shows the Reconnecting label while reconnecting', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(ConnectionStatus.reconnecting));
    expect(find.text('Reconnecting'), findsOneWidget);
  });

  testWidgets('shows the Offline label when offline', (tester) async {
    await tester.pumpWidget(wrap(ConnectionStatus.offline));
    expect(find.text('Offline'), findsOneWidget);
  });
}
