import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/core/usecases/usecase.dart';
import 'package:geo_sync_todo/features/auth/domain/entities/user_entity.dart';
import 'package:geo_sync_todo/features/auth/domain/repositories/auth_repository.dart';

class RegisterUsecase implements UseCase<UserEntity, RegisterParams> {
  final AuthRepository repository;

  RegisterUsecase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams params) async {
    return await repository.register(
      email: params.email,
      password: params.password,
      fullName: params.fullName,
    );
  }
}

class RegisterParams {
  final String email;
  final String password;
  final String fullName;

  RegisterParams({
    required this.email,
    required this.password,
    required this.fullName,
  });
}
