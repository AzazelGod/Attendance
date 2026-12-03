import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/schedule_repository.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/models/subject_schedule.dart';
import 'package:flutter/foundation.dart';
import 'package:table_calendar/table_calendar.dart';

class MagazineViewModel extends ViewModel {
  final UserRepository _usersRepository;
  final ScheduleRepository _schedule;
  List<SubjectSchedule> _list = [];
  bool _isLoading = true;
  String _userGroup = '';
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  MagazineViewModel(this._usersRepository, this._schedule) {
    getSchedule();
  }

  List<SubjectSchedule> get list => _list;
  bool get isLoading => _isLoading;
  DateTime get focusedDay => _focusedDay;
  DateTime get selectedDay => _selectedDay;

  Future<void> getSchedule() async {
    try {
      _isLoading = true;
      notifyListeners();
      _userGroup = (await _usersRepository.currentProfile())?.group ?? '';
      if (_userGroup.isNotEmpty) {
        _list = await _schedule.getLessonsForGroup(_userGroup);
      }
    } catch (e) {
      debugPrint('Ошибка при загрузке расписания: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Пары выбранного дня по времени
  List<SubjectSchedule> getSchedulesForDay(DateTime day) {
    return _list
        .where((schedule) => isSameDay(schedule.classTime, day))
        .toList()
      ..sort((a, b) => a.classTime.compareTo(b.classTime));
  }

  void onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    _selectedDay = selectedDay;
    _focusedDay = focusedDay;
    notifyListeners();
  }

  void onPageChanged(DateTime focusedDay) {
    _focusedDay = focusedDay;
  }

  void goToday() {
    _selectedDay = DateTime.now();
    _focusedDay = DateTime.now();
    notifyListeners();
  }
}
