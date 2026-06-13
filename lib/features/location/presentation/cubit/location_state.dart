import 'package:equatable/equatable.dart';
import '../../domain/entities/user_location.dart';

sealed class LocationState extends Equatable {
  const LocationState();

  @override
  List<Object?> get props => [];
}

class LocationInitial extends LocationState {
  const LocationInitial();
}

class LocationLoading extends LocationState {
  const LocationLoading();
}

class LocationGranted extends LocationState {
  final UserLocation location;

  const LocationGranted(this.location);

  @override
  List<Object?> get props => [location];
}

class LocationDenied extends LocationState {
  final String message;

  const LocationDenied(this.message);

  @override
  List<Object?> get props => [message];
}

class LocationServiceDisabled extends LocationState {
  final String message;

  const LocationServiceDisabled(this.message);

  @override
  List<Object?> get props => [message];
}
