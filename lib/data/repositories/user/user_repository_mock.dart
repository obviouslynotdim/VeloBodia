import '../../../model/user/user.dart';
import '../../../model/user_plan.dart/user_plan.dart';
import 'user_repository.dart';

class UserRepositoryMock implements UserRepository {
  final List<User> _users = [];
  final List<UserPlan> _userPlans = [];

  @override
  Future<List<User>> fetchUsers() async {
    return Future.delayed(Duration(seconds: 3), () {
      return _users;
    });
  }

  @override
  Future<User?> fetchUserById(String id) async {
    return Future.delayed(Duration(seconds: 3), () {
      return _users.firstWhere(
        (user) => user.id == id,
        orElse: () => throw Exception("No user with id $id in the database"),
      );
    });
  }

  @override
  Future<List<UserPlan>> fetchUserPlans() async {
    return Future.delayed(Duration(seconds: 3), () {
      return _userPlans;
    });
  }

  @override
  Future<UserPlan?> fetchUserPlanById(String id) async {
    return Future.delayed(Duration(seconds: 3), () {
      return _userPlans.firstWhere(
        (plan) => plan.id == id,
        orElse: () => throw Exception("No user plan with id $id in the database"),
      );
    });
  }
}
