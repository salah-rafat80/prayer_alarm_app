import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/prayer_time.dart';
import '../../domain/repositories/prayer_times_repository.dart';
import '../../models/prayer_times_model.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/exceptions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/logger.dart';

class PrayerTimesRepositoryImpl implements PrayerTimesRepository {
  final ApiClient _apiClient;
  final SharedPreferences _sharedPreferences;

  static const String _cacheKey = 'cached_prayer_times';

  PrayerTimesRepositoryImpl({
    required ApiClient apiClient,
    required SharedPreferences sharedPreferences,
  })  : _apiClient = apiClient,
        _sharedPreferences = sharedPreferences;

  @override
  Future<PrayerTime> getTodayPrayerTimes(double latitude, double longitude) async {
    final todayStr = DateFormat('dd-MM-yyyy').format(DateTime.now());

    // Save coordinates to use in rescheduling alarms
    await _sharedPreferences.setDouble('last_latitude', latitude);
    await _sharedPreferences.setDouble('last_longitude', longitude);

    // 1. Try to load from cache
    try {
      final cachedJson = _sharedPreferences.getString(_cacheKey);
      if (cachedJson != null) {
        final decoded = jsonDecode(cachedJson) as Map<String, dynamic>;
        final model = PrayerTimesModel.fromJson(decoded);
        if (model.date == todayStr) {
          AppLogger.info('Loaded prayer times from cache for $todayStr');
          return model;
        }
      }
    } catch (e) {
      AppLogger.warning('Failed to load prayer times from cache: $e');
    }

    // 2. Fetch from Aladhan API using parameters
    try {
      final response = await _apiClient.get(
        'timings/$todayStr',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'method': 5, // Egyptian General Authority of Survey
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data as Map<String, dynamic>;
        final model = PrayerTimesModel.fromJson(rawData);

        // Save to cache
        await _sharedPreferences.setString(_cacheKey, jsonEncode(model.toJson()));
        AppLogger.info('Fetched and cached prayer times for $todayStr');

        return model;
      } else {
        throw const ServerFailure('فشل استجابة الخادم لمواقيت الصلاة.');
      }
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on UnexpectedException catch (e) {
      throw UnexpectedFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure('${AppStrings.errorUnexpected}: $e');
    }
  }

  @override
  Future<PrayerTime> getPrayerTimesForDate(double latitude, double longitude, DateTime date) async {
    final dateStr = DateFormat('dd-MM-yyyy').format(date);
    final cacheKey = '${_cacheKey}_$dateStr';

    // 1. Try to load from cache
    try {
      final cachedJson = _sharedPreferences.getString(cacheKey);
      if (cachedJson != null) {
        final decoded = jsonDecode(cachedJson) as Map<String, dynamic>;
        final model = PrayerTimesModel.fromJson(decoded);
        return model;
      }
    } catch (e) {
      AppLogger.warning('Failed to load prayer times from cache for $dateStr: $e');
    }

    // 2. Fetch from Aladhan API
    try {
      final response = await _apiClient.get(
        'timings/$dateStr',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'method': 5, // Egyptian General Authority of Survey
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data as Map<String, dynamic>;
        final model = PrayerTimesModel.fromJson(rawData);

        // Save to cache
        await _sharedPreferences.setString(cacheKey, jsonEncode(model.toJson()));
        AppLogger.info('Fetched and cached prayer times for $dateStr');
        return model;
      } else {
        throw const ServerFailure('فشل استجابة الخادم لمواقيت الصلاة.');
      }
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on UnexpectedException catch (e) {
      throw UnexpectedFailure(e.message);
    } catch (e) {
      throw UnexpectedFailure('${AppStrings.errorUnexpected}: $e');
    }
  }
}
