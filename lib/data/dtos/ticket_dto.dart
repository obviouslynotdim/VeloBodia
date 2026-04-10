import 'package:velobodia/model/ticket/ticket.dart';

class TicketDto {
  final String id;
  final String type;
  final double price;
  final String label;
  final String description;

  const TicketDto({
    required this.id,
    required this.type,
    required this.price,
    required this.label,
    required this.description,
  });

  factory TicketDto.fromMap(Map<String, dynamic> map) => TicketDto(
        id: map['id'],
        type: map['type'],
        price: map['price'],
        label: map['label'],
        description: map['description'],
      );

  Ticket toModel() => Ticket(
        id: id,
        type: type == 'singleWay' ? TicketType.singleWay : TicketType.monthly,
        price: price,
        label: label,
        description: description,
      );
}