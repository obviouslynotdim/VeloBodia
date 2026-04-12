import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:velobodia/data/config/firebase_config.dart';

import 'package:velobodia/model/station/station.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/data/dtos/station_dto.dart';
import 'station_repository.dart';

class StationRepositoryFirebase implements StationRepository {
  final Uri _stationsUri = FirebaseConfig.baseUri.replace(
    path: '/stations.json',
  );
  final Uri _bikeSlotsUri = FirebaseConfig.baseUri.replace(
    path: '/bikeSlots.json',
  );

  @override
  Future<List<Station>> fetchStations() async {
    // fetch stations JSON from Firebase
    final response = await http.get(_stationsUri);

    if (response.statusCode == 200) {
      Map<String, dynamic> stationsJson = json.decode(response.body);
      // fetch bike slots separately
      final bikeSlots = await _fetchBikeSlots();

      // parse each station using DTO
      List<Station> result = [];
      for (final entry in stationsJson.entries) {
        final station = StationDto.fromJson(entry.key, entry.value);

        // attach slots to station
        final stationSlots = bikeSlots
            .where((slot) => slot.id.startsWith('${entry.key}_'))
            .toList();

        result.add(
          Station(
            id: station.id,
            name: station.name,
            latitude: station.latitude,
            longitude: station.longitude,
            totalSlots: station.totalSlots,
            availableSlots: station.availableSlots,
            slots: stationSlots,
          ),
        );
      }
      return result;
    } else {
      throw Exception('Failed to load stations');
    }
  }

  @override
  Future<Station?> fetchStationById(String id) async {
    final response = await http.get(
      _stationsUri.replace(path: '/stations/$id.json'),
    );

    if (response.statusCode == 200) {
      final dynamic responseData = json.decode(response.body);

      if (responseData == null) {
        throw Exception('No station with id $id in the database');
      }

      if (responseData is Map<String, dynamic>) {
        if (responseData.isEmpty) {
          throw Exception('No station with id $id in the database');
        }

        final station = StationDto.fromJson(id, responseData);
        final bikeSlots = await _fetchBikeSlots();
        final stationSlots = bikeSlots
            .where((slot) => slot.id.startsWith('${id}_'))
            .toList();

        return Station(
          id: station.id,
          name: station.name,
          latitude: station.latitude,
          longitude: station.longitude,
          totalSlots: station.totalSlots,
          availableSlots: station.availableSlots,
          slots: stationSlots,
        );
      }

      throw Exception('Invalid station data format');
    } else if (response.statusCode == 404) {
      throw Exception('No station with id $id in the database');
    } else {
      throw Exception('Failed to load station');
    }
  }

  Future<List<BikeSlot>> _fetchBikeSlots() async {
    try {
      final response = await http.get(_bikeSlotsUri);

      if (response.statusCode == 200) {
        Map<String, dynamic> bikeSlotsJson = json.decode(response.body);
        final slots = <BikeSlot>[];

        for (final entry in bikeSlotsJson.entries) {
          final slotData = entry.value as Map<String, dynamic>;
          final stationId = slotData['stationId'] as String?;

          if (stationId != null) {
            final slot = BikeSlot(
              id: '${stationId}_${entry.key}',
              slotNumber: slotData['slotNumber']?.toString() ?? entry.key,
              isAvailable: slotData['isAvailable'] as bool? ?? false,
              bikeId: slotData['bikeId'] as String?,
              bikeName: slotData['bikeName'] as String?,
              bikeImage: slotData['bikeImage'] as String?,
            );
            slots.add(slot);
          }
        }
        return slots;
      } else {
        throw Exception('Failed to load bike slots');
      }
    } catch (e) {
      throw Exception('Failed to fetch bike slots: $e');
    }
  }
}
