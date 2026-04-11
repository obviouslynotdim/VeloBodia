import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:velobodia/data/config/firebase_config.dart';
import 'package:velobodia/model/user/user.dart';

import 'package:velobodia/model/user_plan.dart/user_plan.dart';
import 'package:velobodia/data/dtos/user_dto.dart';
import 'user_repository.dart';

class UserRepositoryFirebase implements UserRepository {
  // Points directly to the activePlanId field on the demo user
  final Uri _activePlanUri = FirebaseConfig.baseUri.replace(path: '/users/${User.id}/activePlanId.json');
  final Uri _plansUri = FirebaseConfig.baseUri.replace(path: '/userPlans.json');

  @override
  Future<String?> fetchActivePlanId() async {
    final response = await http.get(_activePlanUri);

    if (response.statusCode == 200) {
      return json.decode(response.body) as String?;
    } else {
      throw Exception('Failed to load active plan');
    }
  }

  @override
  Future<void> saveActivePlanId(String planId) async {
    // PUT replaces the value with the new planId string
    final response = await http.put(
      _activePlanUri,
      body: json.encode(planId),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to save active plan');
    }
  }

  @override
  Future<List<UserPlan>> fetchUserPlans() async {
    final response = await http.get(_plansUri);

    if (response.statusCode == 200) {
      Map<String, dynamic> plansJson = json.decode(response.body);

      List<UserPlan> result = [];
      for (final entry in plansJson.entries) {
        result.add(UserPlanDto.fromJson(entry.key, entry.value));
      }
      return result;
    } else {
      throw Exception('Failed to load user plans');
    }
  }
}