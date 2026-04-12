import 'package:flutter/foundation.dart';
import 'package:velobodia/data/repositories/subscription/subscription_repository.dart';
import 'package:velobodia/model/subscription/subscription.dart';

class SubscriptionState extends ChangeNotifier {
  SubscriptionState({required this.repository});

  final SubscriptionRepository repository;

  Subscription? _active;

  Subscription? get active => _active;
  bool get hasActive => _active != null;

  bool isActiveId(String id) => _active?.id == id;

  Future<void> setActive(Subscription subscription) async {
    await repository.saveActiveSubscriptionId(subscription.id);
    _active = subscription;
    notifyListeners();
  }

  Future<void> loadActive(List<Subscription> subscriptions) async {
    final String? id = await repository.fetchActiveSubscriptionId();
    if (id == null) {
      clear();
      return;
    }

    for (final Subscription s in subscriptions) {
      if (s.id == id) {
        if (_active?.id != s.id) {
          _active = s;
          notifyListeners();
        }
        return;
      }
    }

    clear();
  }

  Future<void> clear() async {
    if (_active == null) return;
    await repository.clearActiveSubscriptionId();
    _active = null;
    notifyListeners();
  }
}
