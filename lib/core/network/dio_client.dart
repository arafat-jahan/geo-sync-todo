import 'package:dio/dio.dart';
import 'package:geo_sync_todo/core/constants/constants.dart';
import 'package:geo_sync_todo/injection/injection.dart';
import 'package:geo_sync_todo/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:geo_sync_todo/features/auth/data/datasources/auth_remote_data_source.dart';

class DioClient {
  late final Dio dio;

  DioClient() {
    dio = Dio(BaseOptions(
      baseUrl: Constants.baseUrl,
      connectTimeout: Constants.connectTimeout,
      receiveTimeout: Constants.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final authLocalDataSource = getIt<AuthLocalDataSource>();
          final (accessToken, _) = await authLocalDataSource.getTokens();
          if (accessToken != null) {
            options.headers['Authorization'] = 'Bearer $accessToken';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            final authLocalDataSource = getIt<AuthLocalDataSource>();
            final authRemoteDataSource = getIt<AuthRemoteDataSource>();
            final (accessToken, refreshToken) =
                await authLocalDataSource.getTokens();
            if (refreshToken != null) {
              try {
                final user = await authRemoteDataSource.refreshToken(
                    refreshToken: refreshToken);
                if (user.accessToken != null && user.refreshToken != null) {
                  await authLocalDataSource.saveTokens(
                    accessToken: user.accessToken!,
                    refreshToken: user.refreshToken!,
                  );
                  final requestOptions = error.requestOptions;
                  requestOptions.headers['Authorization'] =
                      'Bearer ${user.accessToken}';
                  final response = await dio.fetch(requestOptions);
                  return handler.resolve(response);
                }
              } catch (e) {
                await authLocalDataSource.clearTokens();
                return handler.next(error);
              }
            }
          }
          return handler.next(error);
        },
      ),
    );

    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
  }
}
