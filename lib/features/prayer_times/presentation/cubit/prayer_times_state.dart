import 'package:equatable/equatable.dart';
import '../../domain/entities/prayer_time.dart';
import '../../../../core/network/exceptions.dart';

sealed class PrayerTimesState extends Equatable {
  const PrayerTimesState();

  @override
  List<Object?> get props => [];
}

class PrayerTimesInitial extends PrayerTimesState {
  const PrayerTimesInitial();
}

class PrayerTimesLoading extends PrayerTimesState {
  const PrayerTimesLoading();
}

class PrayerTimesLoaded extends PrayerTimesState {
  final PrayerTime prayerTime;

  const PrayerTimesLoaded(this.prayerTime);

  @override
  List<Object?> get props => [prayerTime];
}

class PrayerTimesError extends PrayerTimesState {
  final Failure failure;

  const PrayerTimesError(this.failure);

  @override
  List<Object?> get props => [failure];
}
