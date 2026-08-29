import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection.dart';
import '../../core/extensions/build_context_extensions.dart';
import '../../core/theme/pulse_spacing.dart';
import '../../core/utils/currency_converter.dart';
import '../../core/utils/currency_math.dart';
import '../../domain/models/order_book_row.dart';
import '../cubit/coin_detail/coin_detail_cubit.dart';
import '../cubit/coin_detail/coin_detail_state.dart';
import '../cubit/currency/currency_cubit.dart';
import '../cubit/fx_rates/fx_rates_cubit.dart';
import '../widgets/change_tag.dart';
import '../widgets/empty_state.dart';
import '../widgets/ltr_number.dart';
import '../widgets/price_area_chart.dart';
import '../widgets/price_text.dart';
import 'alerts_screen.dart';

class CoinDetailScreen extends StatelessWidget {
  const CoinDetailScreen({super.key, required this.displaySymbol});

  final String displaySymbol;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CoinDetailCubit(
        tickerRepository: getIt(),
        displaySymbol: displaySymbol,
      ),
      child: Scaffold(
        appBar: AppBar(title: Text(displaySymbol)),
        body: BlocBuilder<CoinDetailCubit, CoinDetailState>(
          builder: (context, state) => switch (state) {
            CoinDetailLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            CoinDetailError(:final message) => EmptyState(
              title: 'Something went wrong',
              body: message,
            ),
            CoinDetailEmpty() => const EmptyState(
              title: 'No data yet',
              body: 'Waiting for the first price update.',
            ),
            CoinDetailData(:final ticker, :final orderBook) =>
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  PulseSpacing.lg,
                  PulseSpacing.xs,
                  PulseSpacing.lg,
                  PulseSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticker.name,
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(height: PulseSpacing.sm),
                    PriceText(
                      usdAmount: ticker.price,
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: PulseSpacing.sm),
                    Row(
                      children: [
                        ChangeTag(
                          changePercent: ticker.changePercent,
                          fontSize: 12,
                        ),
                        const SizedBox(width: PulseSpacing.sm),
                        Text(
                          context.l10n.change24h,
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(context).hintColor,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PulseSpacing.lg),
                    PriceAreaChart(
                      history: ticker.priceHistory,
                      color: context.pulseColors.forChange(ticker.isUp),
                    ),
                    const SizedBox(height: PulseSpacing.xl),
                    Text(
                      context.l10n.orderBook.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(height: PulseSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _OrderBookSide(
                            label: context.l10n.bids,
                            rows: orderBook.bids,
                            color: context.pulseColors.rise,
                          ),
                        ),
                        const SizedBox(width: PulseSpacing.md),
                        Expanded(
                          child: _OrderBookSide(
                            label: context.l10n.asks,
                            rows: orderBook.asks,
                            color: context.pulseColors.fall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PulseSpacing.xl),
                    Text(
                      context.l10n.converter.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(height: PulseSpacing.sm),
                    _ConverterCard(
                      symbol: ticker.displaySymbol,
                      priceUsd: ticker.price,
                      currencyCode: context.watch<CurrencyCubit>().state,
                      rates: context.watch<FxRatesCubit>().state,
                    ),
                    const SizedBox(height: PulseSpacing.xl),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AlertsScreen(
                              prefillSymbol: ticker.displaySymbol,
                            ),
                          ),
                        ),
                        child: Text(context.l10n.setAlert),
                      ),
                    ),
                  ],
                ),
              ),
          },
        ),
      ),
    );
  }
}

class _OrderBookSide extends StatelessWidget {
  const _OrderBookSide({
    required this.label,
    required this.rows,
    required this.color,
  });

  final String label;
  final List<OrderBookRow> rows;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maxSize = rows.fold<double>(
      1,
      (max, r) => r.size > max ? r.size : max,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor),
        ),
        const SizedBox(height: PulseSpacing.xs),
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1.5),
            child: Stack(
              children: [
                FractionallySizedBox(
                  widthFactor: (row.size / maxSize).clamp(0, 1),
                  child: Container(
                    height: 18,
                    color: color.withValues(alpha: 0.10),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      PriceText(
                        usdAmount: row.price,
                        style: TextStyle(fontSize: 11, color: color),
                      ),
                      LtrNumber(
                        row.size.toStringAsFixed(3),
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A two-way crypto↔fiat amount converter, local to this screen visit.
/// Whichever field the user last edited is authoritative; the other one is
/// derived from it using the coin's live price *converted into the
/// selected display currency* — exactly like the reference design's
/// `converterCrypto`/`converterFiat` state pair, extended to use the real
/// FX rate instead of the raw USD number. This is intentionally *not* part
/// of [CoinDetailCubit]'s state: it's ephemeral per-visit UI state, not
/// something the price stream drives on its own.
class _ConverterCard extends StatefulWidget {
  const _ConverterCard({
    required this.symbol,
    required this.priceUsd,
    required this.currencyCode,
    required this.rates,
  });

  final String symbol;
  final double priceUsd;
  final String currencyCode;
  final Map<String, double> rates;

  double get _priceInCurrency =>
      CurrencyMath.convertFromUsd(priceUsd, currencyCode, rates);

  @override
  State<_ConverterCard> createState() => _ConverterCardState();
}

class _ConverterCardState extends State<_ConverterCard> {
  final TextEditingController _cryptoController = TextEditingController(
    text: '1',
  );
  final TextEditingController _fiatController = TextEditingController();

  /// True once the user has edited the fiat field directly — from then on
  /// both fields hold fixed values instead of tracking the live price,
  /// until the crypto field is edited again.
  bool _fiatIsOverridden = false;

  @override
  void initState() {
    super.initState();
    _recomputeFiatFromCrypto();
  }

  @override
  void didUpdateWidget(covariant _ConverterCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_fiatIsOverridden &&
        oldWidget._priceInCurrency != widget._priceInCurrency) {
      _recomputeFiatFromCrypto();
    }
  }

  @override
  void dispose() {
    _cryptoController.dispose();
    _fiatController.dispose();
    super.dispose();
  }

  void _recomputeFiatFromCrypto() {
    final cryptoAmount = CurrencyConverter.parseAmount(_cryptoController.text);
    final fiat = CurrencyConverter.cryptoToFiat(
      cryptoAmount,
      widget._priceInCurrency,
    );
    _fiatController.text = fiat.toStringAsFixed(2);
  }

  void _onCryptoChanged(String value) {
    setState(() => _fiatIsOverridden = false);
    _recomputeFiatFromCrypto();
  }

  void _onFiatChanged(String value) {
    final fiatAmount = CurrencyConverter.parseAmount(value);
    final crypto = CurrencyConverter.fiatToCrypto(
      fiatAmount,
      widget._priceInCurrency,
    );
    setState(() => _fiatIsOverridden = true);
    _cryptoController.text = crypto.toString();
  }

  @override
  Widget build(BuildContext context) {
    final numAlign = context.isRtl ? TextAlign.left : TextAlign.right;
    return Container(
      padding: const EdgeInsets.all(PulseSpacing.smd),
      decoration: BoxDecoration(
        color: context.pulseColors.surface2,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _ConverterRow(
            label: widget.symbol,
            controller: _cryptoController,
            textAlign: numAlign,
            onChanged: _onCryptoChanged,
          ),
          const SizedBox(height: PulseSpacing.sm),
          Icon(
            Icons.keyboard_arrow_down,
            size: 14,
            color: Theme.of(context).hintColor,
          ),
          const SizedBox(height: PulseSpacing.sm),
          _ConverterRow(
            label: widget.currencyCode,
            controller: _fiatController,
            textAlign: numAlign,
            onChanged: _onFiatChanged,
          ),
        ],
      ),
    );
  }
}

class _ConverterRow extends StatelessWidget {
  const _ConverterRow({
    required this.label,
    required this.controller,
    required this.textAlign,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final TextAlign textAlign;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).hintColor,
            ),
          ),
        ),
        const SizedBox(width: PulseSpacing.sm),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textDirection: TextDirection.ltr,
            textAlign: textAlign,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
