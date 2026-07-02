import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:geo_sync_todo/features/location/domain/entities/location_entity.dart';

part 'location_model.freezed.dart';
part 'location_model.g.dart';

@freezed
class LocationModel with _$LocationModel {
  const LocationModel._();

  const factory LocationModel({
    required String id,
    @JsonKey(name: 'location_name') required String locationName,
    required double latitude,
    required double longitude,
    @JsonKey(name: 'radius_m') required double radiusM,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  }) = _LocationModel;

  factory LocationModel.fromJson(Map<String, dynamic> json) =>
      _$LocationModelFromJson(json);

  LocationEntity toEntity() {
    return LocationEntity(
      id: id,
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      radiusM: radiusM,
      isActive: isActive,
    );
  }

  factory LocationModel.fromEntity(LocationEntity entity) {
    return LocationModel(
      id: entity.id,
      locationName: entity.locationName,
      latitude: entity.latitude,
      longitude: entity.longitude,
      radiusM: entity.radiusM,
      isActive: entity.isActive,
    );
  }
}
