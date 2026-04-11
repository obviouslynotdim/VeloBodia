import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

enum RideStatus { loading, success, error }

class RideViewModel extends ChangeNotifier {
  RideViewModel() {
    _init();
  }

  String _searchQuery = '';
  RideStatus status = RideStatus.loading;
  String? errorMessage;

  String get searchQuery => _searchQuery;

  LatLng get phnomPenhCenter => const LatLng(11.5564, 104.9282);

  Future<void> _init() async {
    status = RideStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 450));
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
}
