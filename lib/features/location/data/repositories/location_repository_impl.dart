import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';
import 'package:geo_sync_todo/features/location/data/datasources/location_local_data_source.dart';
import 'package:geo_sync_todo/features/location/data/datasources/location_remote_data_source.dart';
import 'package:geo_sync_todo/features/location/domain/entities/location_entity.dart';
import 'package:geo_sync_todo/features/location/domain/repositories/location_repository.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationRemoteDataSource remoteDataSource;
  final LocationLocalDataSource localDataSource;
  final Connectivity connectivity;

  LocationRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.connectivity,
  });

  @override
  Future<Either<Failure, List<LocationEntity>>> getLocations() async {
    try {
      final connectivityResults = await connectivity.checkConnectivity();
      final isOnline = !connectivityResults.contains(ConnectivityResult.none);
      if (isOnline) {
        final remoteLocations = await remoteDataSource.getLocations();
        await localDataSource.saveLocations(remoteLocations);
        return Right(remoteLocations.map((e) => e.toEntity()).toList());
      } else {
        final localLocations = await localDataSource.getLocations();
        return Right(localLocations.map((e) => e.toEntity()).toList());
      }
    } catch (e) {
      try {
        final localLocations = await localDataSource.getLocations();
        return Right(localLocations.map((e) => e.toEntity()).toList());
      } catch (e) {
        return Left(CacheFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, LocationEntity>> createLocation({
    required String locationName,
    required double latitude,
    required double longitude,
    required double radiusM,
  }) async {
    try {
      final location = await remoteDataSource.createLocation(
        locationName: locationName,
        latitude: latitude,
        longitude: longitude,
        radiusM: radiusM,
      );
      await localDataSource.saveLocation(location);
      return Right(location.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LocationEntity>> updateLocation({
    required String locationId,
    required String locationName,
    required double latitude,
    required double longitude,
    required double radiusM,
    required bool isActive,
  }) async {
    try {
      final location = await remoteDataSource.updateLocation(
        locationId: locationId,
        locationName: locationName,
        latitude: latitude,
        longitude: longitude,
        radiusM: radiusM,
        isActive: isActive,
      );
      await localDataSource.saveLocation(location);
      return Right(location.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteLocation({
    required String locationId,
  }) async {
    try {
      await remoteDataSource.deleteLocation(locationId: locationId);
      await localDataSource.deleteLocation(locationId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
