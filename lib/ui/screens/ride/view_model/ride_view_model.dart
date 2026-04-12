import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:velobodia/data/repositories/station/station_repository.dart';
import 'package:velobodia/model/station/station.dart';

enum RideStatus { loading, success, error }

// this one i handle the state for the ride screen, including fetching station data, handling search query, and managing map focus
class RideViewModel extends ChangeNotifier {
  RideViewModel({required this.stationRepository}) {
    _init(); // fetch immediately on creation
  }

  final StationRepository stationRepository;

  String _searchQuery = '';
  LatLng? _focusTarget; 
  int _focusTick = 0;
  RideStatus status = RideStatus.loading;
  String? errorMessage;
  List<Station> stations = <Station>[];

  String get searchQuery => _searchQuery;
  LatLng? get focusTarget => _focusTarget;
  int get focusTick => _focusTick;

  LatLng get phnomPenhCenter => const LatLng(11.5564, 104.9282);

 // filter stations based on search query
  List<Station> get filteredStations {
    final String q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) {
      return stations;
    }

    return stations
        .where((station) => station.name.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _init() async {
    status = RideStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      stations = await stationRepository.fetchStations();
      status = RideStatus.success;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      status = RideStatus.error;
    }

    notifyListeners();
  }

  void retry() => _init();

  void updateSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void focusOnStation(Station station) {
    _focusTarget = LatLng(station.latitude, station.longitude);
    _focusTick++;
    _searchQuery = '';
    notifyListeners();
  }

  void selectStationFromMap(Station station) {
    _focusTarget = LatLng(station.latitude, station.longitude);
    _focusTick++;
    notifyListeners();
  }
}
