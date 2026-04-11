import 'package:velobodia/model/user_plan.dart/user_plan.dart';
import 'package:velobodia/model/user_plan.dart/plan_type.dart';

class UserPlanDto {
  static const String idKey = 'id';
  static const String typeKey = 'type';
  static const String labelKey = 'label';
  static const String descriptionKey = 'description';
  static const String priceKey = 'price';
  static const String validUntilKey = 'validUntil';

  static const String ticketType = 'singleWay';
  static const String subscriptionType = 'monthly';

  static UserPlan fromJson(String id, Map<String, dynamic> json) {
    assert(json[typeKey] is String);
    assert(json[labelKey] is String);
    assert(json[descriptionKey] is String);
    assert(json[priceKey] is num);
    assert(json[validUntilKey] is String);

    final planType = switch (json[typeKey] as String) {
      ticketType => PlanType.ticket,
      subscriptionType => PlanType.subscription,
      _ => throw ArgumentError('Unknown plan type: ${json[typeKey]}'),
    };

    return UserPlan(
      id: id,
      label: json[labelKey],
      description: json[descriptionKey],
      price: (json[priceKey] as num).toDouble(),
      validUntil: DateTime.parse(json[validUntilKey]),
      type: planType,
    );
  }

  /// Convert UserPlan to JSON
  Map<String, dynamic> toJson(UserPlan plan) {
    return {
      idKey: plan.id,
      typeKey: switch (plan.type) {
        PlanType.ticket => ticketType,
        PlanType.subscription => subscriptionType,
      },
      labelKey: plan.label,
      descriptionKey: plan.description,
      priceKey: plan.price,
      validUntilKey: plan.validUntil.toIso8601String(),
    };
  }
}