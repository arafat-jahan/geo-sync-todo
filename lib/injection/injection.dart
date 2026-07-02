import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geo_sync_todo/core/isar_collections/location_collection.dart';
import 'package:geo_sync_todo/core/isar_collections/todo_collection.dart';
import 'package:geo_sync_todo/core/network/dio_client.dart';
import 'package:geo_sync_todo/core/services/sync_service.dart';
import 'package:geo_sync_todo/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:geo_sync_todo/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:geo_sync_todo/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:geo_sync_todo/features/auth/domain/repositories/auth_repository.dart';
import 'package:geo_sync_todo/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:geo_sync_todo/features/auth/domain/usecases/login_usecase.dart';
import 'package:geo_sync_todo/features/auth/domain/usecases/logout_usecase.dart';
import 'package:geo_sync_todo/features/auth/domain/usecases/refresh_token_usecase.dart';
import 'package:geo_sync_todo/features/auth/domain/usecases/register_usecase.dart';
import 'package:geo_sync_todo/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:geo_sync_todo/features/location/data/datasources/location_local_data_source.dart';
import 'package:geo_sync_todo/features/location/data/datasources/location_remote_data_source.dart';
import 'package:geo_sync_todo/features/location/data/repositories/location_repository_impl.dart';
import 'package:geo_sync_todo/features/location/domain/repositories/location_repository.dart';
import 'package:geo_sync_todo/features/location/domain/usecases/create_location_usecase.dart';
import 'package:geo_sync_todo/features/location/domain/usecases/delete_location_usecase.dart';
import 'package:geo_sync_todo/features/location/domain/usecases/get_locations_usecase.dart';
import 'package:geo_sync_todo/features/location/domain/usecases/update_location_usecase.dart';
import 'package:geo_sync_todo/features/todo/data/datasources/todo_local_data_source.dart';
import 'package:geo_sync_todo/features/todo/data/datasources/todo_remote_data_source.dart';
import 'package:geo_sync_todo/features/todo/data/repositories/todo_repository_impl.dart';
import 'package:geo_sync_todo/features/todo/domain/repositories/todo_repository.dart';
import 'package:geo_sync_todo/features/todo/domain/usecases/get_pending_todos_usecase.dart';
import 'package:geo_sync_todo/features/todo/domain/usecases/get_todos_usecase.dart';
import 'package:geo_sync_todo/features/todo/domain/usecases/sync_todos_usecase.dart';
import 'package:geo_sync_todo/features/todo/domain/usecases/update_todo_usecase.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // External dependencies
  final sharedPrefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPrefs);

  const secureStorage = FlutterSecureStorage();
  getIt.registerSingleton<FlutterSecureStorage>(secureStorage);

  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [TodoCollectionSchema, LocationCollectionSchema],
    directory: dir.path,
  );
  getIt.registerSingleton<Isar>(isar);

  getIt.registerSingleton<Connectivity>(Connectivity());

  // Data sources - must register local first since DioClient depends on them
  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(getIt<DioClient>()),
  );
  
  // Now register DioClient (depends on auth data sources which are now registered)
  getIt.registerSingleton<DioClient>(DioClient());

  getIt.registerLazySingleton<TodoLocalDataSource>(
    () => TodoLocalDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<TodoRemoteDataSource>(
    () => TodoRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<LocationLocalDataSource>(
    () => LocationLocalDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<LocationRemoteDataSource>(
    () => LocationRemoteDataSourceImpl(getIt<DioClient>()),
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
    ),
  );
  getIt.registerLazySingleton<TodoRepository>(
    () => TodoRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      connectivity: getIt(),
    ),
  );
  getIt.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      connectivity: getIt(),
    ),
  );

  // Use cases
  getIt.registerFactory<RegisterUsecase>(
    () => RegisterUsecase(getIt()),
  );
  getIt.registerFactory<LoginUsecase>(
    () => LoginUsecase(getIt()),
  );
  getIt.registerFactory<LogoutUsecase>(
    () => LogoutUsecase(getIt()),
  );
  getIt.registerFactory<GetCurrentUserUsecase>(
    () => GetCurrentUserUsecase(getIt()),
  );
  getIt.registerFactory<RefreshTokenUsecase>(
    () => RefreshTokenUsecase(getIt()),
  );

  // Blocs
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUsecase: getIt(),
      registerUsecase: getIt(),
      getCurrentUserUsecase: getIt(),
    ),
  );
  getIt.registerFactory<GetTodosUsecase>(
    () => GetTodosUsecase(getIt()),
  );
  getIt.registerFactory<UpdateTodoUsecase>(
    () => UpdateTodoUsecase(getIt()),
  );
  getIt.registerFactory<SyncTodosUsecase>(
    () => SyncTodosUsecase(getIt()),
  );
  getIt.registerFactory<GetPendingTodosUsecase>(
    () => GetPendingTodosUsecase(getIt()),
  );
  getIt.registerFactory<GetLocationsUsecase>(
    () => GetLocationsUsecase(getIt()),
  );
  getIt.registerFactory<CreateLocationUsecase>(
    () => CreateLocationUsecase(getIt()),
  );
  getIt.registerFactory<UpdateLocationUsecase>(
    () => UpdateLocationUsecase(getIt()),
  );
  getIt.registerFactory<DeleteLocationUsecase>(
    () => DeleteLocationUsecase(getIt()),
  );

  // Services
  getIt.registerSingleton<SyncService>(
    SyncService(
      syncTodosUsecase: getIt(),
      connectivity: getIt(),
    ),
  );
}
