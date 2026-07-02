import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/core/usecases/usecase.dart';
import 'package:geo_sync_todo/features/location/domain/entities/location_entity.dart';
import 'package:geo_sync_todo/features/location/domain/repositories/location_repository.dart';

class UpdateLocationUsecase implements UseCase<LocationEntity, UpdateLocationParams> {
  final LocationRepository repository;

  UpdateLocationUsecase(this.repository);

  @override
  Future<Either<Failure, LocationEntity>> call(UpdateLocationParams params) async {
    return await repository.updateLocation(
      locationId: params.locationId,
      locationName: params.locationName,
      latitude: params.latitude,
      longitude: params.longitude,
      radiusM: params.radiusM,
      isActive: params.isActive,
    );
  }
}

class UpdateLocationParams {
  final String locationId;
  final String locationName;
  final double latitude;
  final double longitude;
  final double radiusM;
  final bool isActive;

  UpdateLocationParams({
    required this.locationId,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.radiusM,
    required this.isActive,
  });
}
