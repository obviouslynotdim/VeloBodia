import 'package:velobodia/model/station/station.dart';
import 'station_repository.dart';

class StationRepositoryMock implements StationRepository {
  final List<Station> _stations = [];

  @override
  Future<List<Station>> fetchStations() async {
    return Future.delayed(Duration(seconds: 3), () {
      return _stations;
    });
  }

  @override
  Future<Station?> fetchStationById(String id) async {
    return Future.delayed(Duration(seconds: 3), () {
      return _stations.firstWhere(
        (station) => station.id == id,
        orElse: () => throw Exception("No station with id $id in the database"),
      );
    });
  }
}
