import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/alarm_settings.dart';
import '../../domain/usecases/schedule_daily_alarms.dart';
import '../../../prayer_times/models/prayer_times_model.dart';
import '../../../prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'alarm_settings_state.dart';

class AlarmSettingsCubit extends Cubit<AlarmSettingsState> {
  final SharedPreferences _sharedPreferences;
  final ScheduleDailyAlarms _scheduleDailyAlarms;

  static const List<String> prayers = ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء'];

  AlarmSettingsCubit({
    required SharedPreferences sharedPreferences,
    required ScheduleDailyAlarms scheduleDailyAlarms,
  })  : _sharedPreferences = sharedPreferences,
        _scheduleDailyAlarms = scheduleDailyAlarms,
        super(const AlarmSettingsInitial());

  bool get isMockMode => _sharedPreferences.getBool('is_mock_mode') ?? false;

  Future<void> enableMockPrayerTimes(PrayerTimesCubit prayerTimesCubit) async {
    final Map<String, AlarmSettings> currentSettings;
    if (state is AlarmSettingsLoaded) {
      currentSettings = (state as AlarmSettingsLoaded).settings;
    } else if (state is AlarmSettingsUpdated) {
      currentSettings = (state as AlarmSettingsUpdated).settings;
    } else {
      currentSettings = {};
    }

    try {
      final now = DateTime.now();
      
      // Helper function to format time as HH:mm
      String formatTime(DateTime dt) {
        final hour = dt.hour.toString().padLeft(2, '0');
        final minute = dt.minute.toString().padLeft(2, '0');
        return '$hour:$minute';
      }

      // Generate mock times: Fajr in 1m, Dhuhr in 2m, Asr in 3m, Maghrib in 4m, Isha in 5m
      final mockFajr = formatTime(now.add(const Duration(minutes: 1)));
      final mockDhuhr = formatTime(now.add(const Duration(minutes: 2)));
      final mockAsr = formatTime(now.add(const Duration(minutes: 3)));
      final mockMaghrib = formatTime(now.add(const Duration(minutes: 4)));
      final mockIsha = formatTime(now.add(const Duration(minutes: 5)));

      final todayStr = DateFormat('dd-MM-yyyy').format(now);

      final mockModel = PrayerTimesModel(
        date: todayStr,
        readableDate: 'Mock Date',
        hijriDate: 'وضع التجربة 🧪',
        hijriWeekday: 'اليوم التجريبي',
        timezone: 'Africa/Cairo',
        fajr: mockFajr,
        sunrise: mockFajr,
        dhuhr: mockDhuhr,
        asr: mockAsr,
        maghrib: mockMaghrib,
        isha: mockIsha,
      );

      // Write mock model to SharedPreferences cache
      await _sharedPreferences.setString('cached_prayer_times', jsonEncode(mockModel.toJson()));
      
      // Save mock mode flag
      await _sharedPreferences.setBool('is_mock_mode', true);

      // Get last coordinates to refresh
      final lat = _sharedPreferences.getDouble('last_latitude') ?? 30.0444; // Cairo fallback
      final lng = _sharedPreferences.getDouble('last_longitude') ?? 31.2357;

      // Trigger the cubit to load from cache and reschedule alarms
      await prayerTimesCubit.fetchTodayPrayerTimes(lat, lng);

      if (currentSettings.isNotEmpty) {
        emit(AlarmSettingsUpdated(currentSettings, 'تم تفعيل وضع التجربة وجدولة الصلوات (الفجر بعد دقيقة، الظهر بعد دقيقتين...) ⏰'));
        emit(AlarmSettingsLoaded(currentSettings));
      }
    } catch (e) {
      emit(AlarmSettingsFailure(e.toString()));
    }
  }

  Future<void> disableMockPrayerTimes(PrayerTimesCubit prayerTimesCubit) async {
    final Map<String, AlarmSettings> currentSettings;
    if (state is AlarmSettingsLoaded) {
      currentSettings = (state as AlarmSettingsLoaded).settings;
    } else if (state is AlarmSettingsUpdated) {
      currentSettings = (state as AlarmSettingsUpdated).settings;
    } else {
      currentSettings = {};
    }

    try {
      // Clear mock flag and cached times
      await _sharedPreferences.remove('is_mock_mode');
      await _sharedPreferences.remove('cached_prayer_times');
      
      // Get last coordinates to refresh from API
      final lat = _sharedPreferences.getDouble('last_latitude') ?? 30.0444;
      final lng = _sharedPreferences.getDouble('last_longitude') ?? 31.2357;

      // Trigger the cubit to fetch fresh times from Aladhan API and reschedule alarms
      await prayerTimesCubit.fetchTodayPrayerTimes(lat, lng);

      if (currentSettings.isNotEmpty) {
        emit(AlarmSettingsUpdated(currentSettings, 'تم إلغاء وضع التجربة وجلب مواقيت الصلاة الحقيقية 🌐'));
        emit(AlarmSettingsLoaded(currentSettings));
      }
    } catch (e) {
      emit(AlarmSettingsFailure(e.toString()));
    }
  }

  Future<void> loadSettings() async {
    emit(const AlarmSettingsLoading());
    try {
      final Map<String, AlarmSettings> settings = {};
      for (final prayer in prayers) {
        final enabled = _sharedPreferences.getBool('alarm_enabled_$prayer') ?? true;
        final soundName = _sharedPreferences.getString('alarm_sound_$prayer') ?? AlarmSoundType.fullAdhan.name;
        final offset = _sharedPreferences.getInt('alarm_offset_$prayer') ?? 0;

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
      emit(AlarmSettingsLoaded(settings));
    } catch (e) {
      emit(AlarmSettingsFailure(e.toString()));
    }
  }

  Future<void> updatePrayerSettings(AlarmSettings newSettings) async {
    final Map<String, AlarmSettings> currentSettings;
    if (state is AlarmSettingsLoaded) {
      currentSettings = (state as AlarmSettingsLoaded).settings;
    } else if (state is AlarmSettingsUpdated) {
      currentSettings = (state as AlarmSettingsUpdated).settings;
    } else {
      return;
    }

    final updatedSettings = Map<String, AlarmSettings>.from(currentSettings);
    final prayer = newSettings.prayerName;
    updatedSettings[prayer] = newSettings;

    // Emit temporary loaded state to update UI immediately
    emit(AlarmSettingsLoaded(updatedSettings));

    try {
      await _sharedPreferences.setBool('alarm_enabled_$prayer', newSettings.enabled);
      await _sharedPreferences.setString('alarm_sound_$prayer', newSettings.soundType.name);
      await _sharedPreferences.setInt('alarm_offset_$prayer', newSettings.offsetMinutes);

      // Reschedule alarms with the updated settings using stored coordinates
      final lat = _sharedPreferences.getDouble('last_latitude');
      final lng = _sharedPreferences.getDouble('last_longitude');
      if (lat != null && lng != null) {
        final result = await _scheduleDailyAlarms(latitude: lat, longitude: lng);
        result.fold(
          (failure) => emit(AlarmSettingsFailure(failure.message)),
          (_) {
            emit(AlarmSettingsUpdated(updatedSettings, 'تم حفظ تعديلات صلاة $prayer وجدولة التنبيه بنجاح'));
            emit(AlarmSettingsLoaded(updatedSettings));
          },
        );
      } else {
        emit(AlarmSettingsUpdated(updatedSettings, 'تم حفظ إعدادات صلاة $prayer بنجاح'));
        emit(AlarmSettingsLoaded(updatedSettings));
      }
    } catch (e) {
      emit(AlarmSettingsFailure(e.toString()));
    }
  }
}
