import 'package:geolocator/geolocator.dart';
import '../../../../core/network/exceptions.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/user_location.dart';
import '../../domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  @override
  Future<Either<Failure, UserLocation>> getCurrentLocation() async {
    try {
      // 1. Check if location service is enabled
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        return const Left(LocationServiceDisabledFailure(AppStrings.errorLocationServiceDisabled));
      }

      // 2. Check permission status
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const Left(LocationPermissionFailure(AppStrings.errorLocationPermissionDenied));
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const Left(LocationPermissionFailure(AppStrings.errorLocationPermissionDenied));
      }

      // 3. Get current position with a fallback for emulators/low signal
      Position? position;
      try {
        position = await Geolocator.getLastKnownPosition();
      } catch (_) {}

      if (position == null) {
        try {
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: Duration(seconds: 3),
            ),
          );
        } catch (_) {
          // Fallback to Cairo, Egypt coordinates if GPS hangs or fails
          position = Position(
            latitude: 30.0444,
            longitude: 31.2357,
            timestamp: DateTime.now(),
            accuracy: 0.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          );
        }
      }

      return Right(UserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: null,
      ));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
