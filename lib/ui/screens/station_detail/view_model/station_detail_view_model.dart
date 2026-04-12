import 'package:flutter/foundation.dart';
import 'package:velobodia/data/repositories/bike/bike_repository.dart';
import 'package:velobodia/data/repositories/station/station_repository.dart';
import 'package:velobodia/model/bike/bike.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/model/station/station.dart';

enum StationStatus { loading, success, error }

class StationDetailViewModel extends ChangeNotifier {
  StationDetailViewModel({
    required this.stationRepository,
    required this.bikeRepository,
    required this.stationId,
  }) {
    _init();
  }

  final StationRepository stationRepository;
  final BikeRepository bikeRepository;
  final String stationId;

  StationStatus status = StationStatus.loading;
  String? errorMessage;
  Station? station;
  String? selectedSlotId;
  Map<String, Bike?> bikeDetailsCache = {};

  int get availableBikes => station?.availableSlots ?? 0;
  int get totalSlots => station?.totalSlots ?? 0;
  List<BikeSlot> get slots {
    final list = (station?.slots ?? <BikeSlot>[])
        .where((slot) => !slot.isAvailable)
        .toList();
    list.sort((a, b) {
      final aNum = int.tryParse(a.slotNumber);
      final bNum = int.tryParse(b.slotNumber);
      if (aNum != null && bNum != null) return aNum.compareTo(bNum);
      return a.slotNumber.compareTo(b.slotNumber);
    });
    return list;
  }

  BikeSlot? get selectedSlot {
    if (selectedSlotId == null) return null;
    try {
      return slots.firstWhere((slot) => slot.id == selectedSlotId);
    } catch (e) {
      return null;
    }
  }

  Bike? getBikeDetailsForSlot(String slotId) {
    return bikeDetailsCache[slotId];
  }

  Future<void> _init() async {
    status = StationStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      station = await stationRepository.fetchStationById(stationId);
      // Pre-load bike details for all slots
      await _loadBikeDetailsForSlots();
      status = StationStatus.success;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      status = StationStatus.error;
    }

    notifyListeners();
  }

  Future<void> _loadBikeDetailsForSlots() async {
    if (station?.slots == null) return;

    for (final slot in station!.slots) {
      if (slot.bikeId != null && !bikeDetailsCache.containsKey(slot.id)) {
        try {
          final bike = await bikeRepository.fetchBikeById(slot.bikeId!);
          bikeDetailsCache[slot.id] = bike;
        } catch (e) {
          bikeDetailsCache[slot.id] = null;
        }
      }
    }
  }

  void retry() => _init();

  Future<void> selectSlot(String slotId) async {
    if (selectedSlotId == slotId) return;

    // Only allow selecting slots that have a bike
    BikeSlot? targetSlot;
    for (final slot in station?.slots ?? <BikeSlot>[]) {
      if (slot.id == slotId) {
        targetSlot = slot;
        break;
      }
    }
    if (targetSlot == null || targetSlot.isAvailable) return;

    selectedSlotId = slotId;

    // Pre-load bike details if not already loaded
    if (targetSlot.bikeId != null &&
        !bikeDetailsCache.containsKey(targetSlot.id)) {
      try {
        final bike = await bikeRepository.fetchBikeById(targetSlot.bikeId!);
        bikeDetailsCache[targetSlot.id] = bike;
      } catch (e) {
        bikeDetailsCache[targetSlot.id] = null;
      }
    }

    notifyListeners();
  }
}
