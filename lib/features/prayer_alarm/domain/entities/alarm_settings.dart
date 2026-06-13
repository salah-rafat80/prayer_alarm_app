import 'package:equatable/equatable.dart';

enum AlarmSoundType {
  silent,
  beep,
  fullAdhan,
}

class AlarmSettings extends Equatable {
  final String prayerName; // e.g. "الفجر", "الظهر", etc.
  final bool enabled;
  final AlarmSoundType soundType;
  final int offsetMinutes; // Early/late reminder in minutes

  const AlarmSettings({
    required this.prayerName,
    required this.enabled,
    required this.soundType,
    required this.offsetMinutes,
  });

  AlarmSettings copyWith({
    String? prayerName,
    bool? enabled,
    AlarmSoundType? soundType,
    int? offsetMinutes,
  }) {
    return AlarmSettings(
      prayerName: prayerName ?? this.prayerName,
      enabled: enabled ?? this.enabled,
      soundType: soundType ?? this.soundType,
      offsetMinutes: offsetMinutes ?? this.offsetMinutes,
    );
  }

  @override
  List<Object?> get props => [prayerName, enabled, soundType, offsetMinutes];
}
