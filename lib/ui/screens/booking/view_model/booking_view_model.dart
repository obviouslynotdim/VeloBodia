import 'package:flutter/foundation.dart';
import 'package:velobodia/data/repositories/bike/bike_repository.dart';
import 'package:velobodia/data/repositories/station/station_repository.dart';
import 'package:velobodia/model/bike/bike.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/model/station/station.dart';
import 'package:velobodia/model/subscription/subscription.dart';

enum BookingStatus { loading, success, error }

class BookingViewModel extends ChangeNotifier {
  BookingViewModel({
    required this.stationRepository,
    required this.bikeRepository,
    required this.stationId,
    required this.slotId,
    required this.activeSubscription,
  }) {
    _init();
  }

  final StationRepository stationRepository;
  final BikeRepository bikeRepository;
  final String stationId;
  final String slotId;
  final Subscription? activeSubscription;

  BookingStatus status = BookingStatus.loading;
  String? errorMessage;
  Station? station;
  BikeSlot? selectedSlot;
  Bike? bikeDetails;

  // Getters
  String get stationCode => station?.id.toUpperCase() ?? '';
  String get stationName => station?.name ?? '';
  int get availableBikes => station?.availableSlots ?? 0;
  Bike? get selectedBike => bikeDetails;
  String get rideDurationLabel {
    final minutes = activeSubscription?.rideDuration.inMinutes;
    if (minutes == null) return '--';
    return '$minutes min';
  }

  Future<void> _init() async {
    status = BookingStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      station = await stationRepository.fetchStationById(stationId);

      if (station != null) {
        selectedSlot = station!.slots.firstWhere(
          (slot) => slot.id == slotId,
          orElse: () => throw Exception('Slot not found'),
        );

        if (selectedSlot?.bikeId != null) {
          bikeDetails = await bikeRepository.fetchBikeById(selectedSlot!.bikeId!);
        }
      }

      status = BookingStatus.success;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      status = BookingStatus.error;
    }

    notifyListeners();
  }

  void retry() => _init();

  Future<void> changeSlot(String newSlotId) async {
    if (station == null) return;

    try {
      selectedSlot = station!.slots.firstWhere(
        (slot) => slot.id == newSlotId,
        orElse: () => throw Exception('Slot not found'),
      );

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

  void confirmRide() {
    status = BookingStatus.loading;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 500), () {
      status = BookingStatus.success;
      notifyListeners();
    });
  }
}
