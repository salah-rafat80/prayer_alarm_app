import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';
import '../../features/prayer_times/domain/repositories/prayer_times_repository.dart';
import '../../features/prayer_times/data/repositories/prayer_times_repository_impl.dart';
import '../../features/prayer_times/domain/usecases/get_today_prayer_times.dart';
import '../../features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import '../../features/location/domain/repositories/location_repository.dart';
import '../../features/location/data/repositories/location_repository_impl.dart';
import '../../features/location/domain/usecases/get_current_location.dart';
import '../../features/location/presentation/cubit/location_cubit.dart';
import '../../features/prayer_alarm/data/datasources/notification_datasource.dart';
import '../../features/prayer_alarm/domain/repositories/alarm_repository.dart';
import '../../features/prayer_alarm/data/repositories/alarm_repository_impl.dart';
import '../../features/prayer_alarm/domain/usecases/schedule_daily_alarms.dart';
import '../../features/prayer_alarm/presentation/cubit/alarm_settings_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> initDI() async {
  // Core & External Dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  
  sl.registerLazySingleton<Dio>(() => Dio());
  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl<Dio>()));



  // Alarm Feature Dependencies
  final NotificationDatasource notificationDatasource = NotificationDatasourceImpl();
  await notificationDatasource.initialize();
  sl.registerLazySingleton<NotificationDatasource>(() => notificationDatasource);

  sl.registerLazySingleton<AlarmRepository>(() => AlarmRepositoryImpl(
        notificationDatasource: sl<NotificationDatasource>(),
      ));

  sl.registerLazySingleton<ScheduleDailyAlarms>(() => ScheduleDailyAlarms(
        prayerTimesRepository: sl<PrayerTimesRepository>(),
        alarmRepository: sl<AlarmRepository>(),
        sharedPreferences: sl<SharedPreferences>(),
      ));

  // Feature Repositories
  sl.registerLazySingleton<PrayerTimesRepository>(() => PrayerTimesRepositoryImpl(
        apiClient: sl<ApiClient>(),
        sharedPreferences: sl<SharedPreferences>(),
      ));

  // Feature Use Cases
  sl.registerLazySingleton<GetTodayPrayerTimes>(() => GetTodayPrayerTimes(sl<PrayerTimesRepository>()));
  sl.registerLazySingleton<GetCurrentLocation>(() => GetCurrentLocation(sl<LocationRepository>()));

  // Feature Repositories
  sl.registerLazySingleton<LocationRepository>(() => LocationRepositoryImpl());

  sl.registerFactory<PrayerTimesCubit>(() => PrayerTimesCubit(
        getTodayPrayerTimes: sl<GetTodayPrayerTimes>(),
        scheduleDailyAlarms: sl<ScheduleDailyAlarms>(),
      ));

  sl.registerFactory<LocationCubit>(() => LocationCubit(
        getCurrentLocation: sl<GetCurrentLocation>(),
      ));

  sl.registerFactory<AlarmSettingsCubit>(() => AlarmSettingsCubit(
        sharedPreferences: sl<SharedPreferences>(),
        scheduleDailyAlarms: sl<ScheduleDailyAlarms>(),
      ));
}


