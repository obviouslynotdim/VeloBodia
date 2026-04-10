import 'package:velobodia/model/station/station.dart';
 
class StationDto {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final int availableSlots;
  final int totalSlots;
 
  const StationDto({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.availableSlots,
    required this.totalSlots,
  });
 
  factory StationDto.fromMap(Map<String, dynamic> map) => StationDto(
        id: map['id'],
        name: map['name'],
        latitude: map['latitude'],
        longitude: map['longitude'],
        availableSlots: map['availableSlots'],
        totalSlots: map['totalSlots'],
      );
 
  Station toModel() => Station(
        id: id,
        name: name,
        latitude: latitude,
        longitude: longitude,
        availableSlots: availableSlots,
        totalSlots: totalSlots,
      );
}