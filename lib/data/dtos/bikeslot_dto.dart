import 'package:velobodia/model/bike/bike.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';

class BikeSlotDto {
  static const String idKey = 'id';
  static const String slotNumberKey = 'slotNumber';
  static const String isAvailableKey = 'isAvailable';
  static const String bikeIdKey = 'bikeId';
  static const String bikeNameKey = 'bikeName';
  static const String bikeImageKey = 'bikeImage';

  static BikeSlot fromJson(String id, Map<String, dynamic> json) {
    assert(json[slotNumberKey] is String);
    assert(json[isAvailableKey] is bool);
    assert(json[bikeNameKey] is String);
    assert(json[bikeImageKey] is String);

    return BikeSlot(
      id: id,
      slotNumber: json[slotNumberKey],
      isAvailable: json[isAvailableKey],
      bike: json[bikeIdKey] != null
          ? Bike(
              id: json[bikeIdKey],
              name: json[bikeNameKey],
              imageUrl: json[bikeImageKey],
            )
          : null,
    );
  }

  /// Convert BikeSlot to JSON
  Map<String, dynamic> toJson(BikeSlot bikeSlot) {
    return {
      idKey: bikeSlot.id,
      slotNumberKey: bikeSlot.slotNumber,
      isAvailableKey: bikeSlot.isAvailable,
      bikeIdKey: bikeSlot.bike?.id,
      bikeNameKey: bikeSlot.bike?.name,
      bikeImageKey: bikeSlot.bike?.imageUrl,
    };
  }
}