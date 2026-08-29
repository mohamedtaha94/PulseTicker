import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/currency_math.dart';
import '../../core/utils/price_formatter.dart';
import '../cubit/currency/currency_cubit.dart';
import '../cubit/fx_rates/fx_rates_cubit.dart';
import 'ltr_number.dart';

/// Every place a price is shown: converts [usdAmount] into the selected
/// display currency using the live FX rate map and formats it — centralized
/// here so the conversion step can't be forgotten at a new call site, and
/// so a currency change (or a rate refresh) re-renders every price on
/// screen automatically via the two `BlocBuilder`s underneath.
class PriceText extends StatelessWidget {
  const PriceText({super.key, required this.usdAmount, this.style});

  final double usdAmount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CurrencyCubit, String>(
      builder: (context, currency) =>
          BlocBuilder<FxRatesCubit, Map<String, double>>(
            builder: (context, rates) {
              final converted = CurrencyMath.convertFromUsd(
                usdAmount,
                currency,
                rates,
              );
              return LtrNumber(
                PriceFormatter.formatPrice(converted, currency),
                style: style,
              );
            },
          ),
    );
  }
}
