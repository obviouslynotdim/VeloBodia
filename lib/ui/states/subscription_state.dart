import 'package:flutter/foundation.dart';
import 'package:velobodia/model/subscription/subscription.dart';

class SubscriptionState extends ChangeNotifier {
  Subscription? _active;

  Subscription? get active => _active;
  bool get hasActive => _active != null;

  bool isActiveId(String id) => _active?.id == id;

  void setActive(Subscription subscription) {
    _active = subscription;
    notifyListeners();
  }

  void clear() {
    if (_active == null) return;
    _active = null;
    notifyListeners();
  }
}
