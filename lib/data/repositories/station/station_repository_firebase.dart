import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:velobodia/model/station/station.dart';
import 'package:velobodia/data/dtos/station_dto.dart';
import 'station_repository.dart';
import 'package:velobodia/data/config/firebase_config.dart';

class StationRepositoryFirebase implements StationRepository {
  final Uri stationsUri = FirebaseConfig.baseUri.replace(path: '/stations.json');

  @override
  Future<List<Station>> fetchStations() async {
    final http.Response response = await http.get(stationsUri);

    if (response.statusCode == 200) {
      Map<String, dynamic> stationsJson = json.decode(response.body);

      List<Station> result = [];
      for (final entry in stationsJson.entries) {
        result.add(StationDto.fromJson(entry.key, entry.value));
      }
      return result;
    } else {
      throw Exception('Failed to load stations');
    }
  }

  @override
  Future<Station?> fetchStationById(String id) async {
    return null;
  }
}
