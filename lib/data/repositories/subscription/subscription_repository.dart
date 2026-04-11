import 'package:velobodia/model/subscription/subscription.dart';

abstract class SubscriptionRepository {
  Future<String?> fetchActiveSubscriptionId();

  Future<void> saveActiveSubscriptionId(String subscriptionId);

  Future<List<Subscription>> fetchSubscriptions();
}
