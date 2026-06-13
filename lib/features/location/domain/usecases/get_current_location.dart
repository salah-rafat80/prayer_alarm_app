import '../../../../core/network/exceptions.dart';
import '../../../../core/utils/either.dart';
import '../entities/user_location.dart';
import '../repositories/location_repository.dart';

class GetCurrentLocation {
  final LocationRepository _repository;

  GetCurrentLocation(this._repository);

  Future<Either<Failure, UserLocation>> call() {
    return _repository.getCurrentLocation();
  }
}
