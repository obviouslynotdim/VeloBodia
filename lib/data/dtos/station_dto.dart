import 'package:velobodia/model/station/station.dart';

class StationDto {
  static const String idKey = 'id';
  static const String nameKey = 'name';
  static const String latitudeKey = 'latitude';
  static const String longitudeKey = 'longitude';
  static const String availableSlotsKey = 'availableSlots';
  static const String totalSlotsKey = 'totalSlots';

  static Station fromJson(String id, Map<String, dynamic> json) {
    assert(json[nameKey] is String);
    assert(json[latitudeKey] is num);
    assert(json[longitudeKey] is num);
    assert(json[availableSlotsKey] is int);
    assert(json[totalSlotsKey] is int);

    return Station(
      id: id,
      name: json[nameKey],
      latitude: (json[latitudeKey] as num).toDouble(),
      longitude: (json[longitudeKey] as num).toDouble(),
      availableSlots: json[availableSlotsKey],
      totalSlots: json[totalSlotsKey],
    );
  }

  /// Convert Station to JSON
  Map<String, dynamic> toJson(Station station) {
    return {
      idKey: station.id,
      nameKey: station.name,
      latitudeKey: station.latitude,
      longitudeKey: station.longitude,
      availableSlotsKey: station.availableSlots,
      totalSlotsKey: station.totalSlots,
    };
  }
}