enum RentalStatus { pending, confirmed, completed }
 
class Rental {
  final String id;
  final String stationId;
  final String slotId;
  final String bikeId;
  final RentalStatus status;
 
  const Rental({
    required this.id,
    required this.stationId,
    required this.slotId,
    required this.bikeId,
    required this.status,
  });
}