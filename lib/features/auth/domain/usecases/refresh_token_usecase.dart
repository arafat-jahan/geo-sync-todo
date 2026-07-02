import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/core/usecases/usecase.dart';
import 'package:geo_sync_todo/features/auth/domain/entities/user_entity.dart';
import 'package:geo_sync_todo/features/auth/domain/repositories/auth_repository.dart';

class RefreshTokenUsecase implements UseCase<UserEntity, RefreshTokenParams> {
  final AuthRepository repository;

  RefreshTokenUsecase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(RefreshTokenParams params) async {
    return await repository.refreshToken(refreshToken: params.refreshToken);
  }
}

class RefreshTokenParams {
  final String refreshToken;

  RefreshTokenParams({required this.refreshToken});
}
