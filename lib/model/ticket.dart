enum TicketType { singleWay, monthly }
 
class Ticket {
  final String id;
  final TicketType type;
  final double price;
  final String label;
  final String description;
 
  const Ticket({
    required this.id,
    required this.type,
    required this.price,
    required this.label,
    required this.description,
  });
}