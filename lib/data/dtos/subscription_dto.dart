import 'package:velobodia/model/subscription/subscription.dart';

class SubscriptionDto {
  static const String idKey = 'id';
  static const String labelKey = 'label';
  static const String descriptionKey = 'description';
  static const String priceKey = 'price';
  static const String validUntilKey = 'validUntil';

  static Subscription fromJson(String id, Map<String, dynamic> json) {
    assert(json[labelKey] is String);
    assert(json[descriptionKey] is String);
    assert(json[priceKey] is num);
    assert(json[validUntilKey] is String);

    final validUntil = DateTime.parse(json[validUntilKey]);

    return Subscription(
      id: id,
      label: json[labelKey],
      description: json[descriptionKey],
      price: (json[priceKey] as num).toDouble(),
      validUntil: validUntil,
      isActive: validUntil.isAfter(DateTime.now()),
    );
  }

  Map<String, dynamic> toJson(Subscription subscription) {
    return {
      idKey: subscription.id,
      labelKey: subscription.label,
      descriptionKey: subscription.description,
      priceKey: subscription.price,
      validUntilKey: subscription.validUntil.toIso8601String(),
    };
  }
}
