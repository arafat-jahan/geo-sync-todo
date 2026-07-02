import 'package:geo_sync_todo/core/isar_collections/location_collection.dart';
import 'package:geo_sync_todo/features/location/data/models/location_model.dart';
import 'package:isar/isar.dart';

abstract class LocationLocalDataSource {
  Future<List<LocationModel>> getLocations();

  Future<void> saveLocations(List<LocationModel> locations);

  Future<void> saveLocation(LocationModel location);

  Future<LocationModel?> getLocationById(String id);

  Future<void> deleteLocation(String id);
}

class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  final Isar isar;

  LocationLocalDataSourceImpl(this.isar);

  @override
  Future<List<LocationModel>> getLocations() async {
    final collections = await isar.locationCollections.where().findAll();
    return collections
        .map((c) => LocationModel.fromEntity(c.toEntity()))
        .toList();
  }

  @override
  Future<void> saveLocations(List<LocationModel> locations) async {
    final collections =
        locations.map((l) => LocationCollection.fromEntity(l.toEntity())).toList();
    await isar.writeTxn(() async {
      await isar.locationCollections.putAll(collections);
    });
  }

  @override
  Future<void> saveLocation(LocationModel location) async {
    final collection = LocationCollection.fromEntity(location.toEntity());
    await isar.writeTxn(() async {
      await isar.locationCollections.put(collection);
    });
  }

  @override
  Future<LocationModel?> getLocationById(String id) async {
    final collection =
        await isar.locationCollections.filter().locationIdEqualTo(id).findFirst();
    if (collection == null) return null;
    return LocationModel.fromEntity(collection.toEntity());
  }

  @override
  Future<void> deleteLocation(String id) async {
    await isar.writeTxn(() async {
      final idToDelete =
          await isar.locationCollections.filter().locationIdEqualTo(id).idProperty().findFirst();
      if (idToDelete != null) {
        await isar.locationCollections.delete(idToDelete);
      }
    });
  }
}
