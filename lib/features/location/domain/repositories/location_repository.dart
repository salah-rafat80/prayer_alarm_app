import '../../../../core/network/exceptions.dart';
import '../../../../core/utils/either.dart';
import '../entities/user_location.dart';

abstract class LocationRepository {
  Future<Either<Failure, UserLocation>> getCurrentLocation();
}
