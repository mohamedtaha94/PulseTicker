import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Thin wrapper around `flutter_local_notifications` so AlertsCubit only
/// depends on "show this alert" and never touches platform notification
/// APIs directly.
class AlertNotifier {
  AlertNotifier(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        'price_alerts',
        'Price alerts',
        channelDescription:
            'Notifies you when a tracked coin crosses your target price.',
        importance: Importance.high,
        priority: Priority.high,
      );

  Future<void> initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings);
  }

  Future<void> showAlertTriggered({
    required int id,
    required String title,
    required String body,
  }) {
    return _plugin.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: _androidDetails,
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
