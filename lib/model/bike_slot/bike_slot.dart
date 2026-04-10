import 'package:velobodia/model/bike/bike.dart';
 
class BikeSlot {
  final String id;
  final String slotNumber;
  final bool isAvailable;
  final Bike? bike;
 
  const BikeSlot({
    required this.id,
    required this.slotNumber,
    required this.isAvailable,
    this.bike,
  });

  @override
  String toString() {
    return 'BikeSlot(id: $id, slotNumber: $slotNumber, isAvailable: $isAvailable, bike: $bike)';
  }
}