import 'plan_type.dart';

class UserPlan {
  final String id;
  final String label;
  final String description;
  final double price;
  final DateTime validUntil;
  final PlanType type;

  const UserPlan({
    required this.id,
    required this.label,
    required this.description,
    required this.price,
    required this.validUntil,
    required this.type,
  });

  bool get isActive => validUntil.isAfter(DateTime.now());

  @override
  String toString() {
    return 'UserPlan(type: $type, id: $id, label: $label, description: $description, price: $price, validUntil: $validUntil)';
  }
}