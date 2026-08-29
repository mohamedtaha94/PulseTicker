// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PulseTicker';

  @override
  String get statusLive => 'Live';

  @override
  String get statusReconnecting => 'Reconnecting';

  @override
  String get statusOffline => 'Offline';

  @override
  String get noConnectionTitle => 'No Connection';

  @override
  String get noConnectionBody =>
      'Could not reach the live pricing feed. Showing last known prices.';

  @override
  String get retry => 'Retry';

  @override
  String get reconnectingBanner => 'Reconnecting to live data…';

  @override
  String get change24h => '24H';

  @override
  String get home => 'Home';

  @override
  String get alertsTab => 'Alerts';

  @override
  String get settingsTab => 'Settings';

  @override
  String get setAlert => 'Set Alert';

  @override
  String get orderBook => 'Order Book';

  @override
  String get converter => 'Converter';

  @override
  String get bids => 'Bids';

  @override
  String get asks => 'Asks';

  @override
  String get alertsTitle => 'Price Alerts';

  @override
  String get newAlert => 'New Alert';

  @override
  String get coinLabel => 'Coin';

  @override
  String get directionLabel => 'Direction';

  @override
  String get above => 'Above';

  @override
  String get below => 'Below';

  @override
  String get thresholdLabel => 'Target price';

  @override
  String get save => 'Save Alert';

  @override
  String get activeAlerts => 'Active Alerts';

  @override
  String get emptyAlertsTitle => 'No active alerts';

  @override
  String get emptyAlertsBody => 'Create one above to get notified.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get themeLabel => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get languageLabel => 'Language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get emptyListTitle => 'No coins yet';

  @override
  String get emptyListBody => 'Waiting for the first price update.';

  @override
  String get alertTriggeredTitle => 'Price alert';

  @override
  String alertTriggeredBody(String coin, String direction, String price) {
    return '$coin crossed $direction $price';
  }
}
