import '../../../../core/network/exceptions.dart';
import '../../../../core/utils/either.dart';
import '../../../prayer_times/domain/entities/prayer_time.dart';
import '../../domain/entities/alarm_settings.dart';
import '../../domain/repositories/alarm_repository.dart';
import '../datasources/notification_datasource.dart';

class AlarmRepositoryImpl implements AlarmRepository {
  final NotificationDatasource notificationDatasource;

  AlarmRepositoryImpl({required this.notificationDatasource});

  @override
  Future<Either<Failure, void>> scheduleAlarms({
    required List<PrayerTime> prayerTimes,
    required Map<String, AlarmSettings> settings,
  }) async {
    try {
      // First, cancel all notifications to schedule fresh ones
      await notificationDatasource.cancelAll();

      final now = DateTime.now();

      for (final prayerTime in prayerTimes) {
        // Parse gregorian date e.g. "24-04-2021"
        final dateParts = prayerTime.date.split('-');
        if (dateParts.length < 3) continue;

        final day = int.tryParse(dateParts[0]) ?? now.day;
        final month = int.tryParse(dateParts[1]) ?? now.month;
        final year = int.tryParse(dateParts[2]) ?? now.year;
        final baseDate = DateTime(year, month, day);

        final prayers = ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء'];

        for (final prayerName in prayers) {
          final setting = settings[prayerName] ?? AlarmSettings(
            prayerName: prayerName,
            enabled: true,
            soundType: AlarmSoundType.fullAdhan,
            offsetMinutes: 0,
          );

          if (!setting.enabled) continue;

          final prayerDateTime = prayerTime.getPrayerDateTime(prayerName, baseDate);
          final prayerId = _getPrayerId(prayerName);

          // Apply offset: positive = late reminder (add), negative = early reminder (add negative duration)
          final scheduledTime = prayerDateTime.add(Duration(minutes: setting.offsetMinutes));

          if (scheduledTime.isAfter(now)) {
            // Replace placeholder in notification strings
            final title = _getNotificationTitle(prayerName, setting.offsetMinutes);
            final body = _getNotificationBody(prayerName, setting.offsetMinutes);

            final notificationId = _getNotificationId(baseDate.day, prayerId);

            await notificationDatasource.schedulePrayerNotification(
              id: notificationId,
              title: title,
              body: body,
              scheduledDateTime: scheduledTime,
              soundType: setting.soundType.name,
            );
          }
        }
      }

      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> cancelAllAlarms() async {
    try {
      await notificationDatasource.cancelAll();
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> cancelAlarm(String prayerName) async {
    try {
      final prayerId = _getPrayerId(prayerName);
      final now = DateTime.now();
      
      // Cancel notifications for today and tomorrow
      final todayId = _getNotificationId(now.day, prayerId);
      final tomorrowId = _getNotificationId(now.add(const Duration(days: 1)).day, prayerId);

      await notificationDatasource.cancel(todayId);
      await notificationDatasource.cancel(tomorrowId);

      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  int _getNotificationId(int dayOfMonth, int prayerId) {
    return dayOfMonth * 10 + prayerId;
  }

  int _getPrayerId(String name) {
    switch (name) {
      case 'الفجر':
      case 'Fajr':
        return 1;
      case 'الظهر':
      case 'Dhuhr':
        return 2;
      case 'العصر':
      case 'Asr':
        return 3;
      case 'المغرب':
      case 'Maghrib':
        return 4;
      case 'العشاء':
      case 'Isha':
        return 5;
      default:
        return 0;
    }
  }

  String _getNotificationTitle(String prayerName, int offsetMinutes) {
    if (offsetMinutes < 0) {
      return 'اقترب موعد صلاة $prayerName';
    } else if (offsetMinutes > 0) {
      return 'تنبيه صلاة $prayerName';
    } else {
      return 'حان موعد صلاة $prayerName';
    }
  }

  String _getNotificationBody(String prayerName, int offsetMinutes) {
    if (offsetMinutes < 0) {
      final absoluteMinutes = offsetMinutes.abs();
      return 'تذكير: متبقي $absoluteMinutes دقائق على رفع أذان صلاة $prayerName.';
    } else if (offsetMinutes > 0) {
      return 'تنبيه: مضى على موعد صلاة $prayerName نحو $offsetMinutes دقائق.';
    } else {
      return 'أقم صلاتك، حان الآن موعد أذان $prayerName حسب توقيتك المحلي.';
    }
  }
}
