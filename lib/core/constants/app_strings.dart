class AppStrings {
  AppStrings._();

  static const String appName = 'منبه الصلاة';
  static const String errorLocationPermissionDenied = 'تم رفض إذن الوصول إلى الموقع الجغرافي. يرجى تفعيل الإذن لعرض أوقات الصلاة دقيقة.';
  static const String errorLocationPermissionPermanentlyDenied = 'إذن الموقع الجغرافي مرفوض بشكل دائم. يرجى تفعيله من إعدادات الهاتف.';
  static const String errorLocationServiceDisabled = 'خدمات تحديد الموقع معطلة. يرجى تفعيل الموقع (GPS) في هاتفك.';
  static const String errorNetwork = 'حدث خطأ في الاتصال بالشبكة. يرجى التحقق من اتصال الإنترنت.';
  static const String errorUnexpected = 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.';
  
  static const String fajr = 'الفجر';
  static const String dhuhr = 'الظهر';
  static const String asr = 'العصر';
  static const String maghrib = 'المغرب';
  static const String isha = 'العشاء';

  static const String nextPrayer = 'الصلاة القادمة';
  static const String remainingTime = 'الوقت المتبقي';
  static const String prayerTimesForToday = 'أوقات الصلاة اليوم';
  static const String settings = 'الإعدادات';
  static const String customizeAlarm = 'تخصيص التنبيهات';
  static const String alarmSound = 'صوت التنبيه';
  static const String alarmBeforeMinutes = 'التنبيه قبل الصلاة بـ';
  static const String saveSettings = 'حفظ الإعدادات';
  static const String settingsSavedSuccessfully = 'تم حفظ الإعدادات بنجاح';
  static const String notificationTitle = 'حان موعد صلاة {prayerName}';
  static const String notificationBody = 'أقم صلاتك، حان الآن موعد أذان {prayerName} حسب توقيتك المحلي.';
  static const String preNotificationTitle = 'اقترب موعد صلاة {prayerName}';
  static const String preNotificationBody = 'تذكير: متبقي {minutes} دقائق على رفع أذان {prayerName}.';
  
  static const String retry = 'إعادة المحاولة';
  static const String loadingPrayerTimes = 'جاري تحميل أوقات الصلاة...';
  static const String loadingLocation = 'جاري تحديد موقعك الجغرافي...';
  static const String minutesUnit = 'دقائق';
  static const String minuteUnit = 'دقيقة';
  
  static const String alarmEnabled = 'تفعيل التنبيه';
  static const String alarmDisabled = 'إيقاف التنبيه';
  
  static const String defaultNotificationSound = 'الافتراضي';
  static const String customNotificationSound = 'صوت مخصص';
}
