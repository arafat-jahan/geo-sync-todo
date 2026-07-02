import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  final String id;
  final String locationName;
  final double latitude;
  final double longitude;
  final double radiusM;
  final bool isActive;

  const LocationEntity({
    required this.id,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.radiusM,
    this.isActive = true,
  });

  @override
  List<Object> get props => [
        id,
        locationName,
        latitude,
        longitude,
        radiusM,
        isActive,
      ];

  LocationEntity copyWith({
    String? id,
    String? locationName,
    double? latitude,
    double? longitude,
    double? radiusM,
    bool? isActive,
  }) {
    return LocationEntity(
      id: id ?? this.id,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusM: radiusM ?? this.radiusM,
      isActive: isActive ?? this.isActive,
    );
  }
}
