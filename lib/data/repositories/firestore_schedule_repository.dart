import 'package:attendance_check/domain/repositories/schedule_repository.dart';
import 'package:attendance_check/domain/models/schedule_template.dart';
import 'package:attendance_check/domain/models/subject_schedule.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreScheduleRepository implements ScheduleRepository {
  final FirebaseFirestore _firestore;

  FirestoreScheduleRepository(this._firestore);

  // ---- Шаблон расписания: schedule_templates/{группа} ----
  @override
  Future<ScheduleTemplate> getScheduleTemplate(String group) async {
    final doc =
        await _firestore.collection('schedule_templates').doc(group).get();
    return ScheduleTemplate.fromMap(group, doc.data());
  }

  @override
  Future<void> saveScheduleTemplate(ScheduleTemplate template) async {
    await _firestore
        .collection('schedule_templates')
        .doc(template.group)
        .set(template.toMap());
  }

  // ---- Конкретные занятия: schedules/{id} ----
  @override
  Future<List<SubjectSchedule>> getLessonsForGroup(String group) async {
    final snapshot = await _firestore
        .collection('schedules')
        .where('group', isEqualTo: group)
        .get();
    return snapshot.docs
        .map((doc) => SubjectSchedule.fromMap(doc.data(), id: doc.id))
        .toList();
  }

  @override
  Future<List<SubjectSchedule>> getLessonsForTeacher(String teacherUid) async {
    final snapshot = await _firestore
        .collection('schedules')
        .where('teacherUid', isEqualTo: teacherUid)
        .get();
    return snapshot.docs
        .map((doc) => SubjectSchedule.fromMap(doc.data(), id: doc.id))
        .toList();
  }

  @override
  Future<void> deleteLesson(String id) async {
    await _firestore.collection('schedules').doc(id).delete();
  }

  // Заполняет schedules по шаблону с даты [from] до конца семестра.
  // Будущие занятия группы (с [from]) удаляются и создаются заново,
  // прошедшие не трогаются, чтобы не потерять журнал. Возвращает число созданных занятий.
  @override
  Future<int> generateSchedule(ScheduleTemplate template, DateTime from) async {
    final fromDay = DateTime(from.year, from.month, from.day);
    final ops = <void Function(WriteBatch)>[];

    // Удаляем будущие занятия группы
    final existing = await _firestore
        .collection('schedules')
        .where('group', isEqualTo: template.group)
        .get();
    for (final doc in existing.docs) {
      final classTime = DateTime.tryParse(doc.data()['classTime'] ?? '');
      if (classTime != null && !classTime.isBefore(fromDay)) {
        ops.add((batch) => batch.delete(doc.reference));
      }
    }

    // Создаём занятия на каждый день до конца семестра
    var created = 0;
    for (final (lesson, classTime) in template.occurrencesFrom(fromDay)) {
      final ref = _firestore.collection('schedules').doc();
      final data = {
        'titleSubject': lesson.subjectTitle,
        'typeActivity': lesson.typeActivity,
        'fullNameTeacher': lesson.teacherName,
        'teacherUid': lesson.teacherUid,
        'group': template.group,
        'subgroup': lesson.subgroup,
        'numberAudit': lesson.numberAudit,
        'classTime': classTime.toIso8601String(),
        'pair': lesson.pair,
      };
      ops.add((batch) => batch.set(ref, data));
      created++;
    }

    // В одном batch не больше 500 операций
    for (var i = 0; i < ops.length; i += 400) {
      final batch = _firestore.batch();
      for (final op in ops.skip(i).take(400)) {
        op(batch);
      }
      await batch.commit();
    }
    return created;
  }
}
