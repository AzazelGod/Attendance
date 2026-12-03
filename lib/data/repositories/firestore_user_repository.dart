import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/models/user_app.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:attendance_check/domain/repositories/auth_repository.dart';

class FirestoreUserRepository implements UserRepository {
  final FirebaseFirestore _firestore;
  final AuthRepository _auth;

  FirestoreUserRepository(this._firestore, this._auth);

  @override
  Future<UserApp?> currentProfile() async {
    final uid = _auth.currentUid;
    if (uid == null) return null;
    final snapshot = await _firestore.collection('users').doc(uid).get();
    final data = snapshot.data();
    return data == null ? null : UserApp.fromMap(data, uid: uid);
  }

  @override
  Future<void> saveProfile(UserApp user) async {
    final uid = _auth.currentUid;
    final email = _auth.currentEmail;
    if (uid == null || email == null) throw StateError('Требуется вход');
    await _firestore.collection('users').doc(uid).set({
      'name': user.name,
      'surname': user.surname,
      'patronymic': user.patronymic,
      'email': email,
      'phoneNumber': user.phoneNumber,
      'group': user.group,
      'rule': user.rule,
    });
  }

  @override
  Future<List<UserApp>> usersInGroup(String group) async {
    if (group.isEmpty) return [];
    final snapshot = await _firestore
        .collection('users')
        .where('group', isEqualTo: group)
        .get();
    return snapshot.docs
        .map((doc) => UserApp.fromMap(doc.data(), uid: doc.id))
        .toList();
  }

  @override
  Future<List<UserApp>> getAllUsersWithIds() async {
    final snapshot = await _firestore.collection('users').get();
    return snapshot.docs
        .map((doc) => UserApp.fromMap(doc.data(), uid: doc.id))
        .toList();
  }

  @override
  Future<void> updateUserRoleAndGroup(
      String uid, String rule, String group) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .update({'rule': rule, 'group': group});
  }
}
