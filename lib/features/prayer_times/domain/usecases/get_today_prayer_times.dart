import '../entities/prayer_time.dart';
import '../repositories/prayer_times_repository.dart';

class GetTodayPrayerTimes {
  final PrayerTimesRepository repository;

  GetTodayPrayerTimes(this.repository);

  Future<PrayerTime> call(double latitude, double longitude) {
    return repository.getTodayPrayerTimes(latitude, longitude);
  }
}
