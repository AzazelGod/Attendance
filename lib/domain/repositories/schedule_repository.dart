import 'package:attendance_check/domain/models/schedule_template.dart';
import 'package:attendance_check/domain/models/subject_schedule.dart';

abstract interface class ScheduleRepository {
  Future<ScheduleTemplate> getScheduleTemplate(String group);
  Future<void> saveScheduleTemplate(ScheduleTemplate template);
  Future<List<SubjectSchedule>> getLessonsForGroup(String group);
  Future<List<SubjectSchedule>> getLessonsForTeacher(String teacherUid);
  Future<void> deleteLesson(String id);
  Future<int> generateSchedule(ScheduleTemplate template, DateTime from);
}
