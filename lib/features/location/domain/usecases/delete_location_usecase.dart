import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/core/usecases/usecase.dart';
import 'package:geo_sync_todo/features/location/domain/repositories/location_repository.dart';

class DeleteLocationUsecase implements UseCase<void, DeleteLocationParams> {
  final LocationRepository repository;

  DeleteLocationUsecase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteLocationParams params) async {
    return await repository.deleteLocation(locationId: params.locationId);
  }
}

class DeleteLocationParams {
  final String locationId;

  DeleteLocationParams({required this.locationId});
}
