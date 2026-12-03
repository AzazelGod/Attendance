import 'dart:convert';

import 'package:attendance_check/domain/models/subject_schedule.dart';
import 'package:attendance_check/domain/models/user_app.dart';
import 'package:attendance_check/domain/repositories/attendance_repository.dart';
import 'package:attendance_check/domain/repositories/auth_repository.dart';
import 'package:attendance_check/domain/repositories/schedule_repository.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/presentation/view_models/hub/qr/qr_code_view_model.dart';
import 'package:attendance_check/presentation/view_models/hub/qr/qr_generation_view_model.dart';
import 'package:attendance_check/presentation/view_models/hub/services/magazine/tag_user_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _Auth extends Fake implements AuthRepository {
  @override
  String get currentEmail => 'student@example.test';
}

class _Users extends Fake implements UserRepository {
  final student = UserApp()
    ..setEmail('student@example.test')
    ..setGroup('БИСО-01-23')
    ..setRule(UserApp.ruleStudent);
  final leader = UserApp()
    ..setEmail('leader@example.test')
    ..setGroup('БИСО-01-23')
    ..setRule(UserApp.ruleHeadman);
  late UserApp me = student;
  @override
  Future<UserApp?> currentProfile() async => me;
  @override
  Future<List<UserApp>> usersInGroup(String group) async =>
      [student, leader].where((u) => u.group == group).toList();
}

class _Schedules extends Fake implements ScheduleRepository {}

class _Attendance implements AttendanceRepository {
  final marks = <(String, String, DateTime, String), String>{};
  Map<String, String> lastChanges = {};
  @override
  Future<void> saveMarks(String group, String subject, DateTime time,
      Map<String, String> changes) async {
    lastChanges = Map.of(changes);
    for (final entry in changes.entries) {
      marks[(group, subject, time, entry.key)] = entry.value;
    }
  }

  @override
  Future<Map<String, String>> loadMarks(String group, String subject,
          DateTime time, Iterable<String> emails) async =>
      {
        for (final email in emails)
          email: marks[(group, subject, time, email)] ?? ''
      };
}

void main() {
  final lesson = SubjectSchedule(
      titleSubject: 'Физика',
      typeActivity: 'Лекция',
      fullNameTeacher: 'Иванов И.И.',
      group: 'БИСО-01-23',
      subgroup: 'Вся группа',
      numberAudit: 301,
      classTime: DateTime(2026, 9, 14, 9));

  test(
      'QR и ручная отметка относятся к одной паре, сохранение старосты не затирает QR',
      () async {
    final users = _Users();
    final attendance = _Attendance();
    users.me = users.leader;
    final journal = TagUserViewModel(lesson, users, attendance);
    await Future<void>.delayed(Duration.zero);
    expect(journal.countOf(''), 2);
    journal.updateUserStatus(users.leader.email, '+');

    users.me = users.student;
    final teacherCode = QrGenerationViewModel(lesson);
    addTearDown(teacherCode.dispose);
    final scanner = QrCodeViewModel(_Auth(), users, _Schedules(), attendance);
    await scanner.onQrScanned(teacherCode.qrData);
    expect(scanner.scanSuccess, isTrue);
    await journal.refresh();
    expect(journal.countOf('+'), 2);
    await journal.saveUserStatus();
    expect(attendance.lastChanges, {users.leader.email: '+'});
    expect(
        attendance.marks[(
          lesson.group,
          lesson.titleSubject,
          lesson.classTime,
          users.student.email
        )],
        '+');
  });

  test('Просмотр журнала студентом не записывает отметок', () async {
    final users = _Users();
    final attendance = _Attendance();
    final journal = TagUserViewModel(lesson, users, attendance);
    await Future<void>.delayed(Duration.zero);
    expect(journal.canEdit, isFalse);
    journal.updateUserStatus(users.student.email, '+');
    await journal.saveUserStatus();
    expect(journal.hasChanges, isFalse);
    expect(attendance.marks, isEmpty);
  });

  test('Старый QR и QR другой группы не дают отметки', () async {
    final users = _Users();
    final attendance = _Attendance();
    final scanner = QrCodeViewModel(_Auth(), users, _Schedules(), attendance);
    final code = QrGenerationViewModel(lesson);
    addTearDown(code.dispose);
    final payload = jsonDecode(code.qrData) as Map<String, dynamic>;
    await scanner.onQrScanned(jsonEncode({...payload, 'ts': 0}));
    expect(scanner.scanSuccess, isFalse);
    scanner.resetScan();
    users.student.setGroup('БИСО-02-23');
    await scanner.onQrScanned(code.qrData);
    expect(scanner.scanSuccess, isFalse);
    expect(attendance.marks, isEmpty);
  });
}
