import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/repositories/auth_repository.dart';
import 'package:attendance_check/domain/models/user_app.dart';
import 'package:flutter/foundation.dart';

class ProfileViewModel extends ViewModel {
  final AuthRepository _auth;
  final UserRepository _usersRepository;
  late UserApp _userApp;
  bool isLoading = true; // Состояние загрузки

  ProfileViewModel(this._auth, this._usersRepository) {
    _userApp = UserApp();
    getUser();
  }

  Future<void> getUser() async {
    try {
      isLoading = true;
      notifyListeners();
      _userApp = await _usersRepository.currentProfile() ?? UserApp();
    } catch (e) {
      debugPrint("Ошибка при загрузке данных пользователя: $e");
    } finally {
      isLoading = false; // Завершаем загрузку
      notifyListeners(); // Обновляем UI
    }
  }

  String get name => _userApp.fullName;

  String get group => _userApp.needsGroup
      ? (_userApp.group.isEmpty ? 'не назначена' : _userApp.group)
      : '—';

  String get rule => _userApp.hasRule ? _userApp.rule : 'не назначена';

  String get email => _userApp.email;

  String get phoneNumber => _userApp.phoneNumber;

  Future<void> logout() => _auth.logout();
}
