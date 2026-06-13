class PrayerTimesHelper {
  // Format Duration left to "HH:mm:ss"
  static String formatDuration(Duration duration) {
    if (duration.isNegative) return "00:00:00";
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  // Format 24-hour time "15:45" to Arabic 12-hour "3:45 م"
  static String formatTime12Hour(String time24) {
    final cleanTime = time24.split(' ')[0];
    final parts = cleanTime.split(':');
    if (parts.length < 2) return time24;

    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;

    final period = hour >= 12 ? 'م' : 'ص';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;

    final minuteStr = minute.toString().padLeft(2, '0');
    return '$hour12:$minuteStr $period';
  }

  // Translate timezone to Arabic city name
  static String getLocationName(String timezone) {
    if (timezone.isEmpty) return 'موقعك الحالي';
    final parts = timezone.split('/');
    if (parts.isNotEmpty) {
      final city = parts.last.replaceAll('_', ' ');
      switch (city.toLowerCase()) {
        case 'dubai':
          return 'دبي';
        case 'cairo':
          return 'القاهرة';
        case 'riyadh':
          return 'الرياض';
        case 'mecca':
          return 'مكة المكرمة';
        default:
          return city;
      }
    }
    return timezone;
  }
}
