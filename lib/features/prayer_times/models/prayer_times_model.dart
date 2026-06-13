import '../domain/entities/prayer_time.dart';

class PrayerTimesModel extends PrayerTime {
  const PrayerTimesModel({
    required super.date,
    required super.readableDate,
    required super.hijriDate,
    required super.hijriWeekday,
    required super.timezone,
    required super.fajr,
    required super.sunrise,
    required super.dhuhr,
    required super.asr,
    required super.maghrib,
    required super.isha,
  });

  factory PrayerTimesModel.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('data')) {
      final data = json['data'] as Map<String, dynamic>;
      final timings = data['timings'] as Map<String, dynamic>;
      final dateObj = data['date'] as Map<String, dynamic>;
      final hijri = dateObj['hijri'] as Map<String, dynamic>;
      final hijriMonth = hijri['month'] as Map<String, dynamic>;
      final hijriWeekdayObj = hijri['weekday'] as Map<String, dynamic>;
      
      final hijriDay = hijri['day'] as String;
      final hijriMonthAr = hijriMonth['ar'] as String;
      final hijriYear = hijri['year'] as String;
      final formattedHijri = '$hijriDay $hijriMonthAr $hijriYear';
      
      final meta = data['meta'] as Map<String, dynamic>? ?? {};

      return PrayerTimesModel(
        date: dateObj['gregorian']?['date'] as String? ?? '',
        readableDate: dateObj['readable'] as String? ?? '',
        hijriDate: formattedHijri,
        hijriWeekday: hijriWeekdayObj['ar'] as String? ?? '',
        timezone: meta['timezone'] as String? ?? 'UTC',
        fajr: timings['Fajr'] as String? ?? '',
        sunrise: timings['Sunrise'] as String? ?? '',
        dhuhr: timings['Dhuhr'] as String? ?? '',
        asr: timings['Asr'] as String? ?? '',
        maghrib: timings['Maghrib'] as String? ?? '',
        isha: timings['Isha'] as String? ?? '',
      );
    } else {
      return PrayerTimesModel(
        date: json['date'] as String? ?? '',
        readableDate: json['readableDate'] as String? ?? '',
        hijriDate: json['hijriDate'] as String? ?? '',
        hijriWeekday: json['hijriWeekday'] as String? ?? '',
        timezone: json['timezone'] as String? ?? 'UTC',
        fajr: json['fajr'] as String? ?? '',
        sunrise: json['sunrise'] as String? ?? '',
        dhuhr: json['dhuhr'] as String? ?? '',
        asr: json['asr'] as String? ?? '',
        maghrib: json['maghrib'] as String? ?? '',
        isha: json['isha'] as String? ?? '',
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'readableDate': readableDate,
      'hijriDate': hijriDate,
      'hijriWeekday': hijriWeekday,
      'timezone': timezone,
      'fajr': fajr,
      'sunrise': sunrise,
      'dhuhr': dhuhr,
      'asr': asr,
      'maghrib': maghrib,
      'isha': isha,
    };
  }

  PrayerTimesModel copyWith({
    String? date,
    String? readableDate,
    String? hijriDate,
    String? hijriWeekday,
    String? timezone,
    String? fajr,
    String? sunrise,
    String? dhuhr,
    String? asr,
    String? maghrib,
    String? isha,
  }) {
    return PrayerTimesModel(
      date: date ?? this.date,
      readableDate: readableDate ?? this.readableDate,
      hijriDate: hijriDate ?? this.hijriDate,
      hijriWeekday: hijriWeekday ?? this.hijriWeekday,
      timezone: timezone ?? this.timezone,
      fajr: fajr ?? this.fajr,
      sunrise: sunrise ?? this.sunrise,
      dhuhr: dhuhr ?? this.dhuhr,
      asr: asr ?? this.asr,
      maghrib: maghrib ?? this.maghrib,
      isha: isha ?? this.isha,
    );
  }
}
