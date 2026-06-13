import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/exceptions.dart';
import '../../../../core/utils/either.dart';
import '../../../prayer_times/domain/entities/prayer_time.dart';
import '../../../prayer_times/domain/repositories/prayer_times_repository.dart';
import '../entities/alarm_settings.dart';
import '../repositories/alarm_repository.dart';

class ScheduleDailyAlarms {
  final PrayerTimesRepository prayerTimesRepository;
  final AlarmRepository alarmRepository;
  final SharedPreferences sharedPreferences;

  ScheduleDailyAlarms({
    required this.prayerTimesRepository,
    required this.alarmRepository,
    required this.sharedPreferences,
  });

  Future<Either<Failure, void>> call({
    required double latitude,
    required double longitude,
  }) async {
    try {
      // 1. Load settings from SharedPreferences
      final Map<String, AlarmSettings> settings = {};
      const prayers = ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء'];
      
      for (final prayer in prayers) {
        final enabled = sharedPreferences.getBool('alarm_enabled_$prayer') ?? true;
        final soundName = sharedPreferences.getString('alarm_sound_$prayer') ?? AlarmSoundType.fullAdhan.name;
        final offset = sharedPreferences.getInt('alarm_offset_$prayer') ?? 0;

        final soundType = AlarmSoundType.values.firstWhere(
          (e) => e.name == soundName,
          orElse: () => AlarmSoundType.fullAdhan,
        );

        settings[prayer] = AlarmSettings(
          prayerName: prayer,
          enabled: enabled,
          soundType: soundType,
          offsetMinutes: offset,
        );
      }

      final List<PrayerTime> prayerTimesList = [];
      
      // 2. Get today's prayer times
      final todayTimes = await prayerTimesRepository.getTodayPrayerTimes(latitude, longitude);
      prayerTimesList.add(todayTimes);

      // 3. Check if current time is past Isha
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);
      final ishaDateTime = todayTimes.getPrayerDateTime('العشاء', todayDate);

      // 4. If past Isha, fetch tomorrow's prayer times
      if (now.isAfter(ishaDateTime)) {
        final tomorrow = now.add(const Duration(days: 1));
        final tomorrowTimes = await prayerTimesRepository.getPrayerTimesForDate(
          latitude,
          longitude,
          tomorrow,
        );
        prayerTimesList.add(tomorrowTimes);
      }

      // 5. Schedule via repository
      return await alarmRepository.scheduleAlarms(
        prayerTimes: prayerTimesList,
        settings: settings,
      );
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
