import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/core/usecases/usecase.dart';
import 'package:geo_sync_todo/features/auth/domain/entities/user_entity.dart';
import 'package:geo_sync_todo/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUsecase implements UseCase<UserEntity, NoParams> {
  final AuthRepository repository;

  GetCurrentUserUsecase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) async {
    return await repository.getCurrentUser();
  }
}
