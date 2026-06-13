import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_today_prayer_times.dart';
import 'prayer_times_state.dart';
import '../../../../core/network/exceptions.dart';
import '../../../prayer_alarm/domain/usecases/schedule_daily_alarms.dart';

class PrayerTimesCubit extends Cubit<PrayerTimesState> {
  final GetTodayPrayerTimes _getTodayPrayerTimes;
  final ScheduleDailyAlarms _scheduleDailyAlarms;

  PrayerTimesCubit({
    required GetTodayPrayerTimes getTodayPrayerTimes,
    required ScheduleDailyAlarms scheduleDailyAlarms,
  })  : _getTodayPrayerTimes = getTodayPrayerTimes,
        _scheduleDailyAlarms = scheduleDailyAlarms,
        super(const PrayerTimesInitial());

  Future<void> fetchTodayPrayerTimes(double latitude, double longitude) async {
    emit(const PrayerTimesLoading());
    try {
      final prayerTime = await _getTodayPrayerTimes(latitude, longitude);
      emit(PrayerTimesLoaded(prayerTime));
      
      // Automatically schedule daily alarms/notifications based on settings
      await _scheduleDailyAlarms(latitude: latitude, longitude: longitude);
    } on Failure catch (failure) {
      emit(PrayerTimesError(failure));
    } catch (e) {
      emit(PrayerTimesError(UnexpectedFailure(e.toString())));
    }
  }

  void emitError(Failure failure) {
    emit(PrayerTimesError(failure));
  }
}
