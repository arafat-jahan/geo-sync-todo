import 'package:geo_sync_todo/features/location/domain/entities/location_entity.dart';
import 'package:isar/isar.dart';

part 'location_collection.g.dart';

@collection
class LocationCollection {
  Id id = Isar.autoIncrement;
  @Index(unique: true, replace: true)
  late String locationId;
  late String locationName;
  late double latitude;
  late double longitude;
  late double radiusM;
  late bool isActive;

  LocationEntity toEntity() {
    return LocationEntity(
      id: locationId,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      radiusM: radiusM,
      isActive: isActive,
    );
  }

  static LocationCollection fromEntity(LocationEntity entity) {
    return LocationCollection()
      ..locationId = entity.id
      ..locationName = entity.locationName
      ..latitude = entity.latitude
      ..longitude = entity.longitude
      ..radiusM = entity.radiusM
      ..isActive = entity.isActive;
  }
}
