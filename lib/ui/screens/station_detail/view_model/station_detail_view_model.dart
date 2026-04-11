import 'package:flutter/foundation.dart';
import 'package:velobodia/data/repositories/station/station_repository.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/model/station/station.dart';

enum StationStatus { loading, success, error }

class StationDetailViewModel extends ChangeNotifier {
  StationDetailViewModel({
    required this.stationRepository,
    required this.stationId,
  }) {
    _init();
  }

  final StationRepository stationRepository;
  final String stationId;

  StationStatus status = StationStatus.loading;
  String? errorMessage;
  Station? station;
  String? selectedSlotId;

  int get availableBikes => station?.availableSlots ?? 0;
  int get totalSlots => station?.totalSlots ?? 0;
  List<BikeSlot> get slots => station?.slots ?? <BikeSlot>[];

  BikeSlot? get selectedSlot {
    if (selectedSlotId == null) return null;
    try {
      return slots.firstWhere((slot) => slot.id == selectedSlotId);
    } catch (e) {
      return null;
    }
  }

  Future<void> _init() async {
    status = StationStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      station = await stationRepository.fetchStationById(stationId);
      status = StationStatus.success;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      status = StationStatus.error;
    }

    notifyListeners();
  }

  void retry() => _init();

  void selectSlot(String slotId) {
    if (selectedSlotId == slotId) return;
    selectedSlotId = slotId;
    notifyListeners();
  }
}
