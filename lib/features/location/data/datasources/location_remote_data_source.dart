import 'package:geo_sync_todo/core/network/dio_client.dart';
import 'package:geo_sync_todo/features/location/data/models/location_model.dart';

abstract class LocationRemoteDataSource {
  Future<List<LocationModel>> getLocations();

  Future<LocationModel> createLocation({
    required String locationName,
    required double latitude,
    required double longitude,
    required double radiusM,
  });

  Future<LocationModel> updateLocation({
    required String locationId,
    required String locationName,
    required double latitude,
    required double longitude,
    required double radiusM,
    required bool isActive,
  });

  Future<void> deleteLocation({
    required String locationId,
  });
}

class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  final DioClient dioClient;

  LocationRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<LocationModel>> getLocations() async {
    final response = await dioClient.dio.get('/api/v1/locations');
    final List<dynamic> data = response.data as List;
    return data.map((json) => LocationModel.fromJson(json)).toList();
  }

  @override
  Future<LocationModel> createLocation({
    required String locationName,
    required double latitude,
    required double longitude,
    required double radiusM,
  }) async {
    final response = await dioClient.dio.post(
      '/api/v1/locations',
      data: {
        'location_name': locationName,
        'latitude': latitude,
        'longitude': longitude,
        'radius_m': radiusM,
      },
    );
    return LocationModel.fromJson(response.data);
  }

  @override
  Future<LocationModel> updateLocation({
    required String locationId,
    required String locationName,
    required double latitude,
    required double longitude,
    required double radiusM,
    required bool isActive,
  }) async {
    final response = await dioClient.dio.put(
      '/api/v1/locations/$locationId',
      data: {
        'location_name': locationName,
        'latitude': latitude,
        'longitude': longitude,
        'radius_m': radiusM,
        'is_active': isActive,
      },
    );
    return LocationModel.fromJson(response.data);
  }

  @override
  Future<void> deleteLocation({
    required String locationId,
  }) async {
    await dioClient.dio.delete('/api/v1/locations/$locationId');
  }
}
