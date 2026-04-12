import 'package:flutter/foundation.dart';
import 'package:velobodia/data/repositories/subscription/subscription_repository.dart';
import 'package:velobodia/model/subscription/subscription.dart';
import 'package:velobodia/ui/states/subscription_state.dart';

enum SubscriptionStatus { loading, success, error }

class SubscriptionViewModel extends ChangeNotifier {
  SubscriptionViewModel({
    required this.subscriptionRepository,
    required this.subscriptionState,
  }) {
    _init();
  }

  final SubscriptionRepository subscriptionRepository;
  final SubscriptionState subscriptionState;

  SubscriptionStatus status = SubscriptionStatus.loading;
  String? errorMessage;
  List<Subscription> subscriptions = <Subscription>[];
  String? selectedSubscriptionId;

  Subscription? get selectedSubscription {
    if (selectedSubscriptionId == null) return null;
    for (final Subscription s in subscriptions) {
      if (s.id == selectedSubscriptionId) return s;
    }
    return null;
  }

  Future<void> _init() async {
    status = SubscriptionStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      subscriptions = await subscriptionRepository.fetchSubscriptions();

      try {
        await subscriptionState.loadActive(subscriptions);
      } catch (_) {
        // Keep subscriptions usable even if active-plan hydration fails.
      }

      selectedSubscriptionId = subscriptionState.active?.id;
      status = SubscriptionStatus.success;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      status = SubscriptionStatus.error;
    }

    notifyListeners();
  }

  void retry() => _init();

  void selectSubscription(String id) {
    if (selectedSubscriptionId == id) return;
    selectedSubscriptionId = id;
    notifyListeners();
  }
}
