import 'package:velobodia/model/subscription/subscription.dart';
import 'subscription_repository.dart';

class SubscriptionRepositoryMock implements SubscriptionRepository {
  String? _activeSubscriptionId;

  @override
  Future<String?> fetchActiveSubscriptionId() async {
    return Future.delayed(
      const Duration(milliseconds: 300),
      () => _activeSubscriptionId,
    );
  }

  @override
  Future<void> saveActiveSubscriptionId(String subscriptionId) async {
    return Future.delayed(const Duration(milliseconds: 300), () {
      _activeSubscriptionId = subscriptionId;
    });
  }

  @override
  Future<List<Subscription>> fetchSubscriptions() async {
    final DateTime now = DateTime.now();
    return Future.delayed(
      const Duration(milliseconds: 300),
      () => <Subscription>[
        Subscription(
          id: 'day_pass',
          label: 'Day Pass',
          description: 'Unlimited 30 minutes rides\nValid for 24 hours',
          price: 3,
          validUntil: now.add(const Duration(days: 1)),
          isActive: false,
        ),
        Subscription(
          id: 'monthly_pass',
          label: 'Monthly Pass - Best Deal',
          description: 'Unlimited 45 minutes rides\nValid for 1 month',
          price: 25,
          validUntil: now.add(const Duration(days: 30)),
          isActive: false,
        ),
        Subscription(
          id: 'annual_pass',
          label: 'Annual Pass',
          description: 'Unlimited 45 minutes rides\nValid for 1 year',
          price: 50,
          validUntil: now.add(const Duration(days: 365)),
          isActive: false,
        ),
      ],
    );
  }
}
