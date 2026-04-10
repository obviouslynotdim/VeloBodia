import 'package:velobodia/model/bike/bike.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
 
class BikeSlotDto {
  final String id;
  final String slotNumber;
  final bool isAvailable;
  final String? bikeId;
  final String name;
  final String imageUrl;
 
  const BikeSlotDto({
    required this.id,
    required this.slotNumber,
    required this.isAvailable,
    required this.name,
    required this.imageUrl,
    this.bikeId,
  });
 
  factory BikeSlotDto.fromMap(Map<String, dynamic> map) => BikeSlotDto(
        id: map['id'],
        slotNumber: map['slotNumber'],
        isAvailable: map['isAvailable'],
        bikeId: map['bikeId'],
        name: map['bikeName'],
        imageUrl: map['bikeImage'],
        );
 
  BikeSlot toModel() => BikeSlot(
        id: id,
        slotNumber: slotNumber,
        isAvailable: isAvailable,
        bike: bikeId != null
            ? Bike(id: bikeId!, name: name, imageUrl: imageUrl)
            : null,
      );
}