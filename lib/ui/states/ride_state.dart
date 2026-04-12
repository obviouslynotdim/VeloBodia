import 'package:flutter/foundation.dart';
import 'package:velobodia/model/bike/bike.dart';
import 'package:velobodia/model/subscription/subscription.dart';

class ActiveRide {
  final Bike bike;
  final Subscription subscription;
  final DateTime startTime;

  const ActiveRide({
    required this.bike,
    required this.subscription,
    required this.startTime,
  });

  Duration get elapsed => DateTime.now().difference(startTime);
  Duration get remaining {
    final r = subscription.rideDuration - elapsed;
    return r.isNegative ? Duration.zero : r;
  }
}

class RideState extends ChangeNotifier {
  ActiveRide? _ride;
  bool _rideJustCompleted = false;

  ActiveRide? get ride => _ride;
  bool get hasActiveRide => _ride != null;
  bool get rideJustCompleted => _rideJustCompleted;

  void startRide(ActiveRide ride) {
    _ride = ride;
    _rideJustCompleted = false;
    notifyListeners();
  }

  void endRide() {
    _ride = null;
    _rideJustCompleted = true;
    notifyListeners();
  }

  void clearCompletion() {
    _rideJustCompleted = false;
    notifyListeners();
  }
}
