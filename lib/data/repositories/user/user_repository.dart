import 'package:velobodia/model/user_plan.dart/user_plan.dart';

abstract class UserRepository {
  // Reads the activePlanId string stored on the demo user
  // Returns null if the user has no plan
  Future<String?> fetchActivePlanId();

  // Writes the planId to the demo user after buying a plan
  Future<void> saveActivePlanId(String planId);

  // Fetches all available plans the user can choose from
  Future<List<UserPlan>> fetchUserPlans();
}