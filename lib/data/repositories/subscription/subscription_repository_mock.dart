import 'package:velobodia/model/subscription/subscription.dart';
import 'subscription_repository.dart';

class SubscriptionRepositoryMock implements SubscriptionRepository {
  String? _activeSubscriptionId;

  @override
  Future<String?> fetchActiveSubscriptionId() async {
    return Future.delayed(const Duration(seconds: 1), () => _activeSubscriptionId);
  }

  @override
  Future<void> saveActiveSubscriptionId(String subscriptionId) async {
    return Future.delayed(const Duration(seconds: 1), () {
      _activeSubscriptionId = subscriptionId;
    });
  }

  @override
  Future<List<Subscription>> fetchSubscriptions() async {
    return Future.delayed(const Duration(seconds: 1), () => []);
  }
}
