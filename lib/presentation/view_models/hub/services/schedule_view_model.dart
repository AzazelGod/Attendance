import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/schedule_repository.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/models/subject_schedule.dart';
import 'package:flutter/foundation.dart';
import 'package:table_calendar/table_calendar.dart';

class ScheduleViewModel extends ViewModel {
  final UserRepository _usersRepository;
  final ScheduleRepository _schedule;
  List<SubjectSchedule> _list = [];
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.week;
  bool _isLoading = true;
  String _userGroup = '';

  ScheduleViewModel(this._usersRepository, this._schedule) {
    _list = [];
    getSchedule();
  }

  Future<void> getSchedule() async {
    try {
      _isLoading = true;
      notifyListeners();

      _userGroup = (await _usersRepository.currentProfile())?.group ?? '';
      _list = _userGroup.isEmpty
          ? []
          : await _schedule.getLessonsForGroup(_userGroup);
    } catch (e) {
      debugPrint('Ошибка при загрузке расписания: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<SubjectSchedule> get list => _list;
  DateTime get focusedDay => _focusedDay;
  DateTime get selectedDay => _selectedDay;
  CalendarFormat get calendarFormat => _calendarFormat;
  bool get isLoading => _isLoading;

  void onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    _selectedDay = selectedDay;
    _focusedDay = focusedDay;
    notifyListeners();
  }

  void onFormatChanged(CalendarFormat format) {
    _calendarFormat = format;
    notifyListeners();
  }

  List<SubjectSchedule> getSchedulesForDay(DateTime day) {
    return _list
        .where((schedule) =>
            schedule.classTime.year == day.year &&
            schedule.classTime.month == day.month &&
            schedule.classTime.day == day.day)
        .toList();
  }
}
