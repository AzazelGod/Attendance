import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/schedule_repository.dart';
import 'package:attendance_check/domain/models/subject_schedule.dart';
import 'package:flutter/foundation.dart';
import 'package:table_calendar/table_calendar.dart';

// Сгенерированные занятия группы по дням: можно убрать пару в конкретный день
class AdminLessonsViewModel extends ViewModel {
  final ScheduleRepository _schedule;
  final String group;
  List<SubjectSchedule> _lessons = [];
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  bool _isLoading = true;

  AdminLessonsViewModel(this.group, this._schedule) {
    load();
  }

  DateTime get focusedDay => _focusedDay;
  DateTime get selectedDay => _selectedDay;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _lessons = await _schedule.getLessonsForGroup(group);
    } catch (e) {
      debugPrint('Ошибка при загрузке занятий: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    _selectedDay = selectedDay;
    _focusedDay = focusedDay;
    notifyListeners();
  }

  List<SubjectSchedule> lessonsForSelectedDay() {
    return _lessons.where((l) => isSameDay(l.classTime, _selectedDay)).toList()
      ..sort((a, b) => a.classTime.compareTo(b.classTime));
  }

  Future<void> deleteLesson(SubjectSchedule lesson) async {
    await _schedule.deleteLesson(lesson.id);
    _lessons.remove(lesson);
    notifyListeners();
  }
}
