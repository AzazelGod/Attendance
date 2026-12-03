import 'package:attendance_check/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;

  FirebaseAuthRepository(this._auth);

  @override
  String? get currentUid => _auth.currentUser?.uid;
  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Future<void> register(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
    } on FirebaseAuthException catch (error) {
      if (error.code == 'email-already-in-use') {
        throw Exception('Пользователь с таким email уже существует');
      }
      rethrow;
    }
  }

  @override
  Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (error) {
      if (const {'user-not-found', 'wrong-password', 'invalid-credential'}
          .contains(error.code)) {
        throw Exception('Неверный email или пароль');
      }
      rethrow;
    }
  }

  @override
  Future<void> logout() => _auth.signOut();
}
