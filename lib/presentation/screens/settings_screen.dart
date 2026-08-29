import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection.dart';
import '../../core/extensions/build_context_extensions.dart';
import '../../core/theme/pulse_spacing.dart';
import '../cubit/currency/currency_cubit.dart';
import '../cubit/locale/locale_cubit.dart';
import '../cubit/theme/theme_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          PulseSpacing.lg,
          PulseSpacing.md,
          PulseSpacing.lg,
          PulseSpacing.xl,
        ),
        children: [
          _FieldLabel(context.l10n.themeLabel),
          BlocBuilder<ThemeCubit, ThemeMode>(
            bloc: getIt<ThemeCubit>(),
            builder: (context, mode) => SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(context.l10n.light),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(context.l10n.dark),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(context.l10n.system),
                ),
              ],
              selected: {mode},
              onSelectionChanged: (selection) =>
                  getIt<ThemeCubit>().changeTheme(selection.first),
            ),
          ),
          const SizedBox(height: PulseSpacing.xl),
          _FieldLabel(context.l10n.currencyLabel),
          BlocBuilder<CurrencyCubit, String>(
            bloc: getIt<CurrencyCubit>(),
            builder: (context, currency) => DropdownButtonFormField<String>(
              initialValue: currency,
              items: [
                for (final code in AppConstants.supportedCurrencies)
                  DropdownMenuItem(
                    value: code,
                    child: Text(_currencyLabel(code)),
                  ),
              ],
              onChanged: (value) =>
                  getIt<CurrencyCubit>().changeCurrency(value!),
            ),
          ),
          const SizedBox(height: PulseSpacing.xl),
          _FieldLabel(context.l10n.languageLabel),
          BlocBuilder<LocaleCubit, Locale>(
            bloc: getIt<LocaleCubit>(),
            builder: (context, locale) => SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'en', label: Text(context.l10n.english)),
                ButtonSegment(value: 'ar', label: Text(context.l10n.arabic)),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (selection) =>
                  getIt<LocaleCubit>().changeLocale(Locale(selection.first)),
            ),
          ),
        ],
      ),
    );
  }

  String _currencyLabel(String code) => switch (code) {
    'USD' => 'USD — US Dollar',
    'EUR' => 'EUR — Euro',
    'GBP' => 'GBP — British Pound',
    'AED' => 'AED — UAE Dirham',
    _ => code,
  };
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PulseSpacing.sm),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
      ),
    );
  }
}
