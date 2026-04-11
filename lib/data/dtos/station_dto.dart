import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/model/station/station.dart';

class StationDto {
  static const String idKey = 'id';
  static const String nameKey = 'name';
  static const String latitudeKey = 'latitude';
  static const String longitudeKey = 'longitude';
  static const String availableSlotsKey = 'availableSlots';
  static const String totalSlotsKey = 'totalSlots';
  static const String slotsKey = 'slots';

  static Station fromJson(String id, Map<String, dynamic> json) {
    assert(json[nameKey] is String);
    assert(json[latitudeKey] is num);
    assert(json[longitudeKey] is num);
    assert(json[availableSlotsKey] is int);
    assert(json[totalSlotsKey] is int);

    // Parse slots if available
    List<BikeSlot> slots = <BikeSlot>[];
    if (json.containsKey(slotsKey) && json[slotsKey] is Map) {
      final Map<String, dynamic> slotsJson =
          json[slotsKey] as Map<String, dynamic>;
      for (final entry in slotsJson.entries) {
        slots.add(_parseSlot(entry.key, entry.value as Map<String, dynamic>));
      }
    }

    return Station(
      id: id,
      name: json[nameKey],
      latitude: (json[latitudeKey] as num).toDouble(),
      longitude: (json[longitudeKey] as num).toDouble(),
      availableSlots: json[availableSlotsKey],
      totalSlots: json[totalSlotsKey],
      slots: slots,
    );
  }

  static BikeSlot _parseSlot(String slotId, Map<String, dynamic> json) {
    return BikeSlot(
      id: slotId,
      slotNumber: json['slotNumber']?.toString() ?? slotId,
      isAvailable: json['isAvailable'] as bool? ?? false,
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