class Pass {
  final String id;
  final String name;
  final DateTime validUntil;
 
  const Pass({
    required this.id,
    required this.name,
    required this.validUntil,
  });
 
  bool get isValid => validUntil.isAfter(DateTime.now());
}