import 'package:velobodia/model/bike/bike.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';

abstract class BikeRepository {
  // Bike methods
  Future<List<Bike>> fetchBikes();
  
  Future<Bike?> fetchBikeById(String id);
  
  // BikeSlot methods
  Future<List<BikeSlot>> fetchBikeSlots();
  
  Future<BikeSlot?> fetchBikeSlotById(String id);
}
