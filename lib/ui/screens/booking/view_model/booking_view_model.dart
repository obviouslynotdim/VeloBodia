import 'package:flutter/foundation.dart';
import 'package:velobodia/data/repositories/bike/bike_repository.dart';
import 'package:velobodia/data/repositories/station/station_repository.dart';
import 'package:velobodia/data/repositories/subscription/subscription_repository.dart';
import 'package:velobodia/model/bike/bike.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/model/station/station.dart';
import 'package:velobodia/model/subscription/subscription.dart';

enum BookingStatus { loading, success, error }

class BookingViewModel extends ChangeNotifier {
  BookingViewModel({
    required this.stationRepository,
    required this.subscriptionRepository,
    required this.bikeRepository,
    required this.stationId,
    required this.slotId,
    required this.subscriptionId,
  }) {
    _init();
  }

  final StationRepository stationRepository;
  final SubscriptionRepository subscriptionRepository;
  final BikeRepository bikeRepository;
  final String stationId;
  final String slotId;
  final String subscriptionId;

  BookingStatus status = BookingStatus.loading;
  String? errorMessage;
  Station? station;
  BikeSlot? selectedSlot;
  Subscription? activeSubscription;
  Bike? bikeDetails;

  // Getters
  String get stationCode => station?.id.toUpperCase() ?? '';
  String get stationName => station?.name ?? '';
  int get availableBikes => station?.availableSlots ?? 0;
  Bike? get selectedBike => bikeDetails;

  Future<void> _init() async {
    status = BookingStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      // Load station
      station = await stationRepository.fetchStationById(stationId);

      // Find selected slot
      if (station != null) {
        selectedSlot = station!.slots.firstWhere(
          (slot) => slot.id == slotId,
          orElse: () => throw Exception('Slot not found'),
        );

        // Load bike details if slot has a bike
        if (selectedSlot?.bikeId != null) {
          bikeDetails = await bikeRepository.fetchBikeById(selectedSlot!.bikeId!);
        }
      }

      // Load subscription
      activeSubscription = await subscriptionRepository.fetchSubscriptions().then(
            (subscriptions) => subscriptions.firstWhere(
              (sub) => sub.id == subscriptionId,
              orElse: () => throw Exception('Subscription not found'),
            ),
          );

      status = BookingStatus.success;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      status = BookingStatus.error;
    }

    notifyListeners();
  }

  void retry() => _init();

  // Change selected slot and load bike details
  Future<void> changeSlot(String newSlotId) async {
    if (station == null) return;

    try {
      selectedSlot = station!.slots.firstWhere(
        (slot) => slot.id == newSlotId,
        orElse: () => throw Exception('Slot not found'),
      );

      // Load bike details if slot has a bike
      if (selectedSlot?.bikeId != null) {
        bikeDetails = await bikeRepository.fetchBikeById(selectedSlot!.bikeId!);
      } else {
        bikeDetails = null;
      }

      notifyListeners();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  // Navigate to pass selection (would be called from the UI)
  void selectPass(Subscription subscription) {
    activeSubscription = subscription;
    notifyListeners();
  }

  // Confirm booking and initiate ride
  void confirmRide() {
    status = BookingStatus.loading;
    notifyListeners();

    // TODO: Implement actual booking confirmation logic
    // This would call a booking repository to create the ride record
    Future.delayed(const Duration(milliseconds: 500), () {
      status = BookingStatus.success;
      notifyListeners();
    });
  }
}
