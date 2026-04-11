import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:velobodia/model/bike/bike.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/data/dtos/bike_dto.dart';
import 'bike_repository.dart';
import 'package:velobodia/data/config/firebase_config.dart';


class BikeRepositoryFirebase implements BikeRepository {
  final Uri bikesUri = FirebaseConfig.baseUri.replace(path: '/bikes.json');
  final Uri bikeSlotsUri = FirebaseConfig.baseUri.replace(path: '/bikeSlots.json');

  @override
  Future<List<Bike>> fetchBikes() async {
    final http.Response response = await http.get(bikesUri);

    if (response.statusCode == 200) {
      Map<String, dynamic> bikesJson = json.decode(response.body);

      List<Bike> result = [];
      for (final entry in bikesJson.entries) {
        result.add(BikeDto.fromJson(entry.key, entry.value));
      }
      return result;
    } else {
      throw Exception('Failed to load bikes');
    }
  }

  @override
  Future<Bike?> fetchBikeById(String id) async {
    return null;
  }

  @override
  Future<List<BikeSlot>> fetchBikeSlots() async {
    final http.Response response = await http.get(bikeSlotsUri);

    if (response.statusCode == 200) {
      Map<String, dynamic> bikeSlotsJson = json.decode(response.body);

      List<BikeSlot> result = [];
      for (final entry in bikeSlotsJson.entries) {
        result.add(BikeSlotDto.fromJson(entry.key, entry.value));
      }
      return result;
    } else {
      throw Exception('Failed to load bike slots');
    }
  }

  @override
  Future<BikeSlot?> fetchBikeSlotById(String id) async {
    return null;
  }
}
