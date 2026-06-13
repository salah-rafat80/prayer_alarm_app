import '../entities/prayer_time.dart';

abstract class PrayerTimesRepository {
  Future<PrayerTime> getTodayPrayerTimes(double latitude, double longitude);
  Future<PrayerTime> getPrayerTimesForDate(double latitude, double longitude, DateTime date);
}
