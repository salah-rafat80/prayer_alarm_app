import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/exceptions.dart';
import '../../domain/usecases/get_current_location.dart';
import 'location_state.dart';

class LocationCubit extends Cubit<LocationState> {
  final GetCurrentLocation _getCurrentLocation;

  LocationCubit({
    required GetCurrentLocation getCurrentLocation,
  })  : _getCurrentLocation = getCurrentLocation,
        super(const LocationInitial());

  Future<void> fetchLocation() async {
    emit(const LocationLoading());
    final result = await _getCurrentLocation();
    result.fold(
      (failure) {
        if (failure is LocationServiceDisabledFailure) {
          emit(LocationServiceDisabled(failure.message));
        } else if (failure is LocationPermissionFailure) {
          emit(LocationDenied(failure.message));
        } else {
          emit(LocationDenied(failure.message));
        }
      },
      (location) {
        emit(LocationGranted(location));
      },
    );
  }
}
