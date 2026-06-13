import '../../../../core/network/exceptions.dart';
import '../../../../core/utils/either.dart';
import '../../../prayer_times/domain/entities/prayer_time.dart';
import '../entities/alarm_settings.dart';

abstract class AlarmRepository {
  Future<Either<Failure, void>> scheduleAlarms({
    required List<PrayerTime> prayerTimes,
    required Map<String, AlarmSettings> settings,
  });

  Future<Either<Failure, void>> cancelAllAlarms();

  Future<Either<Failure, void>> cancelAlarm(String prayerName);
}
