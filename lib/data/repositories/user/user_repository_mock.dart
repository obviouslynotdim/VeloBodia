import 'package:velobodia/model/user_plan.dart/user_plan.dart';
import 'user_repository.dart';

class UserRepositoryMock implements UserRepository {
  String? _activePlanId;

  @override
  Future<String?> fetchActivePlanId() async {
    return Future.delayed(const Duration(seconds: 1), () => _activePlanId);
  }

  @override
  Future<void> saveActivePlanId(String planId) async {
    return Future.delayed(const Duration(seconds: 1), () {
      _activePlanId = planId;
    });
  }

  @override
  Future<List<UserPlan>> fetchUserPlans() async {
    // Plans always come from Firebase — nothing to mock here
    return Future.delayed(const Duration(seconds: 1), () => []);
  }
}