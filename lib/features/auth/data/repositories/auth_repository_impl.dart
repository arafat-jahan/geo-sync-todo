import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:geo_sync_todo/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:geo_sync_todo/features/auth/data/models/user_model.dart';
import 'package:geo_sync_todo/features/auth/domain/entities/user_entity.dart';
import 'package:geo_sync_todo/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, UserEntity>> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final user = await remoteDataSource.register(
        email: email,
        password: password,
        fullName: fullName,
      );
      if (user.accessToken != null && user.refreshToken != null) {
        await localDataSource.saveTokens(
          accessToken: user.accessToken!,
          refreshToken: user.refreshToken!,
        );
      }
      return Right(user.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await remoteDataSource.login(
        email: email,
        password: password,
      );
      if (user.accessToken != null && user.refreshToken != null) {
        await localDataSource.saveTokens(
          accessToken: user.accessToken!,
          refreshToken: user.refreshToken!,
        );
      }
      return Right(user.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> refreshToken({
    required String refreshToken,
  }) async {
    try {
      final user = await remoteDataSource.refreshToken(
        refreshToken: refreshToken,
      );
      if (user.accessToken != null && user.refreshToken != null) {
        await localDataSource.saveTokens(
          accessToken: user.accessToken!,
          refreshToken: user.refreshToken!,
        );
      }
      return Right(user.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      await localDataSource.clearTokens();
      return const Right(null);
    } catch (e) {
      try {
        await localDataSource.clearTokens();
        return const Right(null);
      } catch (e) {
        return Left(CacheFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      final user = await remoteDataSource.getCurrentUser();
      return Right(user.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      await localDataSource.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, (String?, String?)>> getTokens() async {
    try {
      final tokens = await localDataSource.getTokens();
      return Right(tokens);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearTokens() async {
    try {
      await localDataSource.clearTokens();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
