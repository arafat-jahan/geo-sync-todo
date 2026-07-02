import 'package:geo_sync_todo/core/network/dio_client.dart';
import 'package:geo_sync_todo/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
  });

  Future<UserModel> login({
    required String email,
    required String password,
  });

  Future<UserModel> refreshToken({
    required String refreshToken,
  });

  Future<void> logout();

  Future<UserModel> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient dioClient;

  AuthRemoteDataSourceImpl(this.dioClient);

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await dioClient.dio.post(
      '/api/v1/auth/register',
      data: {
        'email': email,
        'password': password,
        'full_name': fullName,
      },
    );
    return UserModel.fromJson(response.data);
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await dioClient.dio.post(
      '/api/v1/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );
    return UserModel.fromJson(response.data);
  }

  @override
  Future<UserModel> refreshToken({
    required String refreshToken,
  }) async {
    final response = await dioClient.dio.post(
      '/api/v1/auth/refresh',
      data: {
        'refresh_token': refreshToken,
      },
    );
    return UserModel.fromJson(response.data);
  }

  @override
  Future<void> logout() async {
    await dioClient.dio.post('/api/v1/auth/logout');
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final response = await dioClient.dio.get('/api/v1/me');
    return UserModel.fromJson(response.data);
  }
}
