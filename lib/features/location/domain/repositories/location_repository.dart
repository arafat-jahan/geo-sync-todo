import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/features/location/domain/entities/location_entity.dart';

abstract class LocationRepository {
  Future<Either<Failure, List<LocationEntity>>> getLocations();

  Future<Either<Failure, LocationEntity>> createLocation({
    required String locationName,
    required double latitude,
    required double longitude,
    required double radiusM,
  });

  Future<Either<Failure, LocationEntity>> updateLocation({
    required String locationId,
    required String locationName,
    required double latitude,
    required double longitude,
    required double radiusM,
    required bool isActive,
  });

  Future<Either<Failure, void>> deleteLocation({
    required String locationId,
  });
}
