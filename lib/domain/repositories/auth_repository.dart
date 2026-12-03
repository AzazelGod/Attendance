abstract interface class AuthRepository {
  String? get currentUid;
  String? get currentEmail;
  Future<void> login(String email, String password);
  Future<void> register(String email, String password);
  Future<void> logout();
}
