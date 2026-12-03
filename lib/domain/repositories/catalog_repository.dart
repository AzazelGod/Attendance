import 'package:attendance_check/domain/models/group_subject.dart';
import 'package:attendance_check/domain/models/subject.dart';

abstract interface class CatalogRepository {
  Future<List<String>> getGroups();
  Future<bool> addGroup(String name);
  Future<void> deleteGroup(String name);
  Future<List<Subject>> getSubjects();
  Future<void> addSubject(String title);
  Future<void> deleteSubject(String id);
  Future<List<GroupSubject>> getGroupSubjects(String group);
  Future<List<GroupSubject>> getGroupSubjectsForTeacher(String teacherUid);
  Future<void> addGroupSubject(GroupSubject groupSubject);
  Future<void> deleteGroupSubject(String id);
}
