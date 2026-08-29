import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection.dart';
import '../../core/extensions/build_context_extensions.dart';
import '../../core/theme/pulse_spacing.dart';
import '../../core/utils/price_formatter.dart';
import '../../domain/models/price_alert.dart';
import '../cubit/alerts/alerts_cubit.dart';
import '../cubit/alerts/alerts_state.dart';
import '../cubit/currency/currency_cubit.dart';
import '../widgets/empty_state.dart';
import '../widgets/ltr_number.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key, this.prefillSymbol});

  final String? prefillSymbol;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late String _draftCoin =
      widget.prefillSymbol ?? AppConstants.trackedSymbols.first.displaySymbol;
  AlertDirection _draftDirection = AlertDirection.above;
  final TextEditingController _thresholdController = TextEditingController();

  @override
  void dispose() {
    _thresholdController.dispose();
    super.dispose();
  }

  void _submit() {
    final threshold = double.tryParse(_thresholdController.text);
    if (threshold == null || threshold <= 0) return;
    getIt<AlertsCubit>().saveAlert(
      coinSymbol: _draftCoin,
      direction: _draftDirection,
      threshold: threshold,
    );
    _thresholdController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.alertsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          PulseSpacing.lg,
          PulseSpacing.xs,
          PulseSpacing.lg,
          PulseSpacing.xl,
        ),
        children: [
          _sectionLabel(context, context.l10n.newAlert),
          const SizedBox(height: PulseSpacing.smd),
          _FieldLabel(context.l10n.coinLabel),
          DropdownButtonFormField<String>(
            initialValue: _draftCoin,
            items: [
              for (final symbol in AppConstants.trackedSymbols)
                DropdownMenuItem(
                  value: symbol.displaySymbol,
                  child: Text('${symbol.displaySymbol} — ${symbol.name}'),
                ),
            ],
            onChanged: (value) => setState(() => _draftCoin = value!),
          ),
          const SizedBox(height: PulseSpacing.smd),
          _FieldLabel(context.l10n.directionLabel),
          SegmentedButton<AlertDirection>(
            segments: [
              ButtonSegment(
                value: AlertDirection.above,
                label: Text(context.l10n.above),
              ),
              ButtonSegment(
                value: AlertDirection.below,
                label: Text(context.l10n.below),
              ),
            ],
            selected: {_draftDirection},
            onSelectionChanged: (selection) =>
                setState(() => _draftDirection = selection.first),
          ),
          const SizedBox(height: PulseSpacing.smd),
          _FieldLabel(context.l10n.thresholdLabel),
          TextField(
            controller: _thresholdController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: '0.00'),
          ),
          const SizedBox(height: PulseSpacing.smd),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              child: Text(context.l10n.save),
            ),
          ),
          const SizedBox(height: PulseSpacing.xl),
          _sectionLabel(context, context.l10n.activeAlerts),
          const SizedBox(height: PulseSpacing.sm),
          BlocBuilder<AlertsCubit, AlertsState>(
            bloc: getIt<AlertsCubit>(),
            builder: (context, state) => switch (state) {
              AlertsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              AlertsError(:final message) => Text(message),
              AlertsEmpty() => EmptyState(
                title: context.l10n.emptyAlertsTitle,
                body: context.l10n.emptyAlertsBody,
                icon: Icon(
                  Icons.notifications_off_outlined,
                  size: 32,
                  color: Theme.of(context).hintColor,
                ),
              ),
              AlertsData(:final alerts) => Column(
                children: [
                  for (final alert in alerts) _AlertCard(alert: alert),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) => Text(
    label.toUpperCase(),
    style: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.6,
      color: Theme.of(context).hintColor,
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final PriceAlert alert;

  @override
  Widget build(BuildContext context) {
    final directionLabel = alert.direction == AlertDirection.above
        ? context.l10n.above
        : context.l10n.below;
    return Card(
      margin: const EdgeInsets.only(bottom: PulseSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PulseSpacing.smd,
          vertical: PulseSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    alert.coinSymbol,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  BlocBuilder<CurrencyCubit, String>(
                    builder: (context, currency) => LtrNumber(
                      '$directionLabel ${PriceFormatter.formatPrice(alert.threshold, currency)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => getIt<AlertsCubit>().deleteAlert(alert.id),
            ),
          ],
        ),
      ),
    );
  }
}
