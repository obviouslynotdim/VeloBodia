import 'package:flutter/foundation.dart';
import 'package:velobodia/data/repositories/subscription/subscription_repository.dart';
import 'package:velobodia/model/subscription/subscription.dart';

enum SubscriptionStatus { loading, success, error }

class SubscriptionViewModel extends ChangeNotifier {
  SubscriptionViewModel({required this.subscriptionRepository}) {
    _init();
  }

  final SubscriptionRepository subscriptionRepository;

  SubscriptionStatus status = SubscriptionStatus.loading;
  String? errorMessage;
  List<Subscription> subscriptions = <Subscription>[];
  String? selectedSubscriptionId;
  bool isSaving = false;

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

  Future<void> confirmSelection() async {
    final String? id = selectedSubscriptionId;
    if (id == null || isSaving) return;

    isSaving = true;
    errorMessage = null;
    notifyListeners();

    isSaving = false;
    notifyListeners();
  }
}
