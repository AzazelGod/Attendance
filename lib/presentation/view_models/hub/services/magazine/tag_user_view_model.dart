import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/attendance_repository.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/models/subject_schedule.dart';
import 'package:attendance_check/domain/models/user_app.dart';
import 'package:flutter/foundation.dart';

class TagUserViewModel extends ViewModel {
  final UserRepository _usersRepository;
  final AttendanceRepository _attendance;
  // Возможные отметки: был / не был / уважительная причина. '' — не отмечен
  static const List<String> statuses = ['+', 'Н', 'У'];

  final SubjectSchedule subject;
  List<UserApp> _users = [];
  bool _isLoading = true;
  bool _isSaving = false;
  bool _canEdit = false;
  Map<String, String> userStatus = {};
  // Кого староста изменил вручную (сохраняем только их, чтобы не затереть свежие QR-отметки)
  final Set<String> _changed = {};

  TagUserViewModel(this.subject, this._usersRepository, this._attendance) {
    getUsers();
  }

  List<UserApp> get users => _users;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  // Отмечать может только староста, студенты только смотрят
  bool get canEdit => _canEdit;
  bool get hasChanges => _changed.isNotEmpty;

  int countOf(String status) =>
      _users.where((u) => (userStatus[u.email] ?? '') == status).length;

  Future<void> getUsers() async {
    try {
      _isLoading = true;
      notifyListeners();

      final me = await _usersRepository.currentProfile() ?? UserApp();
      _canEdit = me.rule == UserApp.ruleHeadman &&
          me.group == subject.group &&
          me.group.isNotEmpty;

      final users = await _usersRepository.usersInGroup(subject.group);
      _users = users.where((u) => u.needsGroup).toList()
        ..sort((a, b) => a.fullName.compareTo(b.fullName));
      await _loadStatuses();
    } catch (e) {
      debugPrint('Ошибка при загрузке пользователей: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadStatuses() async {
    final loaded = await _attendance.loadMarks(subject.group,
        subject.titleSubject, subject.classTime, _users.map((u) => u.email));
    // Несохранённые ручные изменения не теряем
    for (final email in _changed) {
      loaded[email] = userStatus[email] ?? '';
    }
    userStatus = loaded;
  }

  // Подтянуть свежие отметки (например, кто только что отсканировал QR)
  Future<void> refresh() async {
    try {
      await _loadStatuses();
    } catch (e) {
      debugPrint('Ошибка при обновлении отметок: $e');
    }
    notifyListeners();
  }

  // Повторное нажатие на ту же отметку снимает её
  void updateUserStatus(String userId, String status) {
    if (!_canEdit || _isSaving) return;
    userStatus[userId] = userStatus[userId] == status ? '' : status;
    _changed.add(userId);
    notifyListeners();
  }

  Future<String?> saveUserStatus() async {
    if (!_canEdit || _isSaving || _changed.isEmpty) return null;
    _isSaving = true;
    notifyListeners();
    try {
      await _attendance.saveMarks(
          subject.group,
          subject.titleSubject,
          subject.classTime,
          {for (final email in _changed) email: userStatus[email] ?? ''});
      _changed.clear();
      return 'Данные успешно сохранены';
    } catch (_) {
      return 'Ошибка при сохранении данных';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
