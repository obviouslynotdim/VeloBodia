import 'package:velobodia/model/subscription/subscription.dart';

class SubscriptionDto {
  static const String idKey = 'id';
  static const String labelKey = 'label';
  static const String descriptionKey = 'description';
  static const String priceKey = 'price';
  static const String durationInDaysKey = 'durationInDays';

  static Subscription fromJson(String id, Map<String, dynamic> json) {
    assert(json[labelKey] is String);
    assert(json[descriptionKey] is String);
    assert(json[priceKey] is num);
    assert(json[durationInDaysKey] is num);

    return Subscription(
      id: id,
      label: json[labelKey],
      description: json[descriptionKey],
      price: (json[priceKey] as num).toDouble(),
      duration: Duration(days: (json[durationInDaysKey] as num).toInt()),
    );
  }

  Map<String, dynamic> toJson(Subscription subscription) {
    return {
      idKey: subscription.id,
      labelKey: subscription.label,
      descriptionKey: subscription.description,
      priceKey: subscription.price,
      durationInDaysKey: subscription.duration.inDays,
    };
  }
}
