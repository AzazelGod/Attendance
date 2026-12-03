import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:flutter/foundation.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/models/user_app.dart';

class GroupListViewModel extends ViewModel {
  final UserRepository _usersRepository;
  late List<UserApp> _users = [];

  String _userGroup = '';
  bool _isLoading = true;

  GroupListViewModel(this._usersRepository) {
    _users = [];
    getUsers();
  }

  Future<void> getUsers() async {
    try {
      _isLoading = true;
      notifyListeners();

      _userGroup = (await _usersRepository.currentProfile())?.group ?? '';
      _users = await _usersRepository.usersInGroup(_userGroup);
    } catch (e) {
      debugPrint('Ошибка при загрузке пользователей: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool get isLoading => _isLoading;
  List<UserApp> get users => _users;
}
