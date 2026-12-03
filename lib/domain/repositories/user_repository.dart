import 'package:attendance_check/domain/models/user_app.dart';

abstract interface class UserRepository {
  Future<UserApp?> currentProfile();
  Future<void> saveProfile(UserApp user);
  Future<List<UserApp>> usersInGroup(String group);
  Future<List<UserApp>> getAllUsersWithIds();
  Future<void> updateUserRoleAndGroup(String uid, String rule, String group);
}
