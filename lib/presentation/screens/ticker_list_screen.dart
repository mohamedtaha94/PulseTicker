import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection.dart';
import '../../core/extensions/build_context_extensions.dart';
import '../../core/theme/pulse_spacing.dart';
import '../../domain/models/connection_status.dart';
import '../../domain/models/ticker.dart';
import '../cubit/connection/connection_cubit.dart';
import '../cubit/ticker_list/ticker_list_cubit.dart';
import '../cubit/ticker_list/ticker_list_state.dart';
import '../widgets/connection_status_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/ticker_row.dart';
import 'coin_detail_screen.dart';

class TickerListScreen extends StatelessWidget {
  const TickerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.appTitle,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        actions: const [
          ConnectionStatusChip(),
          SizedBox(width: PulseSpacing.lg),
        ],
      ),
      body: const Column(
        children: [
          _ConnectionBanner(),
          Expanded(child: _TickerList()),
        ],
      ),
    );
  }
}

/// Only rebuilds when the *set of symbols* changes (loading finishes, list
/// goes empty/errors, a coin is added) — not on every price tick. Each row
/// below re-selects its own ticker independently, so a BTC tick repaints
/// only the BTC row instead of the whole ListView.
class _TickerList extends StatelessWidget {
  const _TickerList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TickerListCubit, TickerListState>(
      bloc: getIt<TickerListCubit>(),
      buildWhen: (previous, current) =>
          !listEquals(_symbolsOf(previous), _symbolsOf(current)),
      builder: (context, state) => switch (state) {
        TickerListLoading() => const Center(child: CircularProgressIndicator()),
        TickerListError(:final message) => EmptyState(
          title: 'Something went wrong',
          body: message,
        ),
        TickerListEmpty() => EmptyState(
          title: context.l10n.emptyListTitle,
          body: context.l10n.emptyListBody,
        ),
        TickerListData(:final tickers) => ListView.builder(
          itemCount: tickers.length,
          itemBuilder: (context, index) =>
              _TickerListItem(displaySymbol: tickers[index].displaySymbol),
        ),
      },
    );
  }

  List<String>? _symbolsOf(TickerListState state) => state is TickerListData
      ? state.tickers.map((t) => t.displaySymbol).toList()
      : null;
}

class _TickerListItem extends StatelessWidget {
  const _TickerListItem({required this.displaySymbol});

  final String displaySymbol;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<TickerListCubit, TickerListState, Ticker?>(
      bloc: getIt<TickerListCubit>(),
      selector: (state) => state is TickerListData
          ? state.tickers.firstWhere((t) => t.displaySymbol == displaySymbol)
          : null,
      builder: (context, ticker) {
        if (ticker == null) return const SizedBox.shrink();
        return TickerRow(
          ticker: ticker,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  CoinDetailScreen(displaySymbol: ticker.displaySymbol),
            ),
          ),
        );
      },
    );
  }
}

class _ConnectionBanner extends StatelessWidget {
  const _ConnectionBanner();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectionCubit, ConnectionStatus>(
      bloc: getIt<ConnectionCubit>(),
      builder: (context, status) {
        final colors = context.pulseColors;
        if (status == ConnectionStatus.reconnecting) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: PulseSpacing.lg,
              vertical: PulseSpacing.sm,
            ),
            color: colors.surface2,
            child: Text(
              context.l10n.reconnectingBanner,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).hintColor,
              ),
            ),
          );
        }
        if (status == ConnectionStatus.offline) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(PulseSpacing.md),
            color: colors.surface2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.noConnectionTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: PulseSpacing.xs),
                Text(
                  context.l10n.noConnectionBody,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).hintColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: PulseSpacing.xs),
                ElevatedButton(
                  onPressed: () => getIt<ConnectionCubit>().retry(),
                  child: Text(context.l10n.retry),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
