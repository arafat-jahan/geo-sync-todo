import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/core/usecases/usecase.dart';
import 'package:geo_sync_todo/features/location/domain/entities/location_entity.dart';
import 'package:geo_sync_todo/features/location/domain/repositories/location_repository.dart';

class GetLocationsUsecase implements UseCase<List<LocationEntity>, NoParams> {
  final LocationRepository repository;

  GetLocationsUsecase(this.repository);

  @override
  Future<Either<Failure, List<LocationEntity>>> call(NoParams params) async {
    return await repository.getLocations();
  }
}
