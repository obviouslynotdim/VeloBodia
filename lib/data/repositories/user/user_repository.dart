import 'package:velobodia/model/user/user.dart';
import 'package:velobodia/model/user_plan.dart/user_plan.dart';

abstract class UserRepository {
  // User methods
  Future<List<User>> fetchUsers();
  
  Future<User?> fetchUserById(String id);
  
  // UserPlan methods
  Future<List<UserPlan>> fetchUserPlans();
  
  Future<UserPlan?> fetchUserPlanById(String id);
}
