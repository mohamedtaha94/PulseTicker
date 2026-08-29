// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'PulseTicker';

  @override
  String get statusLive => 'مباشر';

  @override
  String get statusReconnecting => 'إعادة الاتصال';

  @override
  String get statusOffline => 'غير متصل';

  @override
  String get noConnectionTitle => 'لا يوجد اتصال';

  @override
  String get noConnectionBody =>
      'تعذر الاتصال بخدمة التسعير المباشر. آخر الأسعار المعروفة معروضة.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get reconnectingBanner => 'إعادة الاتصال بالبيانات المباشرة…';

  @override
  String get change24h => '24 ساعة';

  @override
  String get home => 'الرئيسية';

  @override
  String get alertsTab => 'التنبيهات';

  @override
  String get settingsTab => 'الإعدادات';

  @override
  String get setAlert => 'تعيين تنبيه';

  @override
  String get orderBook => 'دفتر الطلبات';

  @override
  String get converter => 'محول العملات';

  @override
  String get bids => 'شراء';

  @override
  String get asks => 'بيع';

  @override
  String get alertsTitle => 'تنبيهات السعر';

  @override
  String get newAlert => 'تنبيه جديد';

  @override
  String get coinLabel => 'العملة';

  @override
  String get directionLabel => 'الاتجاه';

  @override
  String get above => 'أعلى من';

  @override
  String get below => 'أدنى من';

  @override
  String get thresholdLabel => 'السعر المستهدف';

  @override
  String get save => 'حفظ التنبيه';

  @override
  String get activeAlerts => 'التنبيهات النشطة';

  @override
  String get emptyAlertsTitle => 'لا توجد تنبيهات نشطة';

  @override
  String get emptyAlertsBody => 'أنشئ تنبيهًا أعلاه لتصلك إشعارات.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get themeLabel => 'المظهر';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get system => 'النظام';

  @override
  String get currencyLabel => 'العملة المعروضة';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get emptyListTitle => 'لا توجد عملات بعد';

  @override
  String get emptyListBody => 'في انتظار أول تحديث للسعر.';

  @override
  String get alertTriggeredTitle => 'تنبيه السعر';

  @override
  String alertTriggeredBody(String coin, String direction, String price) {
    return '$coin تجاوز $direction $price';
  }
}
