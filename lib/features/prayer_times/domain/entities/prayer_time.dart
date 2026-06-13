import 'package:equatable/equatable.dart';

class PrayerTime extends Equatable {
  final String date; // Gregorian date DD-MM-YYYY
  final String readableDate; // Gregorian readable date e.g. "24 Apr 2021"
  final String hijriDate; // e.g. "12 رمضان 1442"
  final String hijriWeekday; // e.g. "السبت"
  final String timezone;
  
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;

  const PrayerTime({
    required this.date,
    required this.readableDate,
    required this.hijriDate,
    required this.hijriWeekday,
    required this.timezone,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  // Parse a prayer's HH:mm string and return today's DateTime
  DateTime getPrayerDateTime(String name, DateTime baseDate) {
    String timeStr = '';
    switch (name) {
      case 'Fajr':
      case 'الفجر':
        timeStr = fajr;
        break;
      case 'Sunrise':
      case 'الشروق':
        timeStr = sunrise;
        break;
      case 'Dhuhr':
      case 'الظهر':
        timeStr = dhuhr;
        break;
      case 'Asr':
      case 'العصر':
        timeStr = asr;
        break;
      case 'Maghrib':
      case 'المغرب':
        timeStr = maghrib;
        break;
      case 'Isha':
      case 'العشاء':
        timeStr = isha;
        break;
      default:
        timeStr = '00:00';
    }

    final cleanTime = timeStr.split(' ')[0];
    final parts = cleanTime.split(':');
    if (parts.length < 2) return baseDate;

    final hour = int.tryParse(parts[0]) ?? 0;
    final minute = int.tryParse(parts[1]) ?? 0;

    return DateTime(baseDate.year, baseDate.month, baseDate.day, hour, minute);
  }

  // Determine the next prayer after a given DateTime
  Map<String, dynamic> getNextPrayer(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    
    final f = getPrayerDateTime('الفجر', today);
    final d = getPrayerDateTime('الظهر', today);
    final a = getPrayerDateTime('العصر', today);
    final m = getPrayerDateTime('المغرب', today);
    final i = getPrayerDateTime('العشاء', today);
    
    if (now.isBefore(f)) {
      return {'name': 'الفجر', 'time': f, 'isTomorrow': false};
    } else if (now.isBefore(d)) {
      return {'name': 'الظهر', 'time': d, 'isTomorrow': false};
    } else if (now.isBefore(a)) {
      return {'name': 'العصر', 'time': a, 'isTomorrow': false};
    } else if (now.isBefore(m)) {
      return {'name': 'المغرب', 'time': m, 'isTomorrow': false};
    } else if (now.isBefore(i)) {
      return {'name': 'العشاء', 'time': i, 'isTomorrow': false};
    } else {
      // Tomorrow's Fajr (add 1 day to today's Fajr as fallback)
      final tomorrowFajr = f.add(const Duration(days: 1));
      return {'name': 'الفجر', 'time': tomorrowFajr, 'isTomorrow': true};
    }
  }

  @override
  List<Object?> get props => [
        date,
        readableDate,
        hijriDate,
        hijriWeekday,
        timezone,
        fajr,
        sunrise,
        dhuhr,
        asr,
        maghrib,
        isha,
      ];
}
