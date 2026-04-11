class Subscription {
  final String id;
  final String label;
  final String description;
  final bool isActive;
  final double price;
  final DateTime validUntil;
  
  Subscription({
    required this.id,
    required this.label,
    required this.description,
    required this.isActive,
    required this.price,
    required this.validUntil,
  });
}