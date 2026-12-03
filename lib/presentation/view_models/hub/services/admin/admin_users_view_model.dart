import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/catalog_repository.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/models/user_app.dart';
import 'package:flutter/foundation.dart';

class AdminUsersViewModel extends ViewModel {
  final UserRepository _usersRepository;
  final CatalogRepository _catalog;
  List<UserApp> _users = [];
  List<String> _groups = [];
  bool _isLoading = true;
  bool _onlyIncomplete = false;
  String _search = '';

  AdminUsersViewModel(this._usersRepository, this._catalog) {
    load();
  }

  bool get isLoading => _isLoading;
  bool get onlyIncomplete => _onlyIncomplete;
  List<String> get groups => _groups;

  // Не заполнено: нет роли или нет группы у того, кому она нужна
  static bool isIncomplete(UserApp user) {
    return !user.hasRule || (user.needsGroup && user.group.isEmpty);
  }

  int get incompleteCount => _users.where(isIncomplete).length;

  List<UserApp> get users {
    final search = _search.toLowerCase();
    final list = _users.where((u) {
      if (_onlyIncomplete && !isIncomplete(u)) return false;
      if (search.isEmpty) return true;
      return u.fullName.toLowerCase().contains(search) ||
          u.email.toLowerCase().contains(search) ||
          u.group.toLowerCase().contains(search);
    }).toList();
    // Сначала незаполненные, потом по фамилии
    list.sort((a, b) {
      final ia = isIncomplete(a) ? 0 : 1;
      final ib = isIncomplete(b) ? 0 : 1;
      if (ia != ib) return ia - ib;
      return a.fullName.compareTo(b.fullName);
    });
    return list;
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _users = await _usersRepository.getAllUsersWithIds();
      _groups = await _catalog.getGroups();
    } catch (e) {
      debugPrint('Ошибка при загрузке пользователей: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setOnlyIncomplete(bool value) {
    _onlyIncomplete = value;
    notifyListeners();
  }

  void setSearch(String value) {
    _search = value.trim();
    notifyListeners();
  }

  Future<String?> saveUser(UserApp user, String rule, String group) async {
    final updated = UserApp()..setRule(rule);
    // Преподавателю и администратору группа не нужна
    final newGroup = updated.needsGroup ? group : '';
    try {
      await _usersRepository.updateUserRoleAndGroup(user.uid, rule, newGroup);
      user.setRule(rule);
      user.setGroup(newGroup);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Не удалось сохранить: $e';
    }
  }
}
