import 'package:attendance_check/domain/repositories/catalog_repository.dart';
import 'package:attendance_check/domain/models/group_subject.dart';
import 'package:attendance_check/domain/models/subject.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreCatalogRepository implements CatalogRepository {
  final FirebaseFirestore _firestore;

  FirestoreCatalogRepository(this._firestore);

  // ---- Группы: groups/{название} ----
  @override
  Future<List<String>> getGroups() async {
    final snapshot = await _firestore.collection('groups').get();
    final groups = snapshot.docs.map((doc) => doc.id).toList();
    groups.sort();
    return groups;
  }

  // false, если такая группа уже есть
  @override
  Future<bool> addGroup(String name) async {
    final ref = _firestore.collection('groups').doc(name);
    if ((await ref.get()).exists) return false;
    await ref.set({'name': name});
    return true;
  }

  @override
  Future<void> deleteGroup(String name) async {
    await _firestore.collection('groups').doc(name).delete();
  }

  // ---- Предметы: subjects/{id} ----
  @override
  Future<List<Subject>> getSubjects() async {
    final snapshot = await _firestore.collection('subjects').get();
    final subjects = snapshot.docs
        .map((doc) => Subject(id: doc.id, title: doc.data()['title'] ?? ''))
        .toList();
    subjects.sort((a, b) => a.title.compareTo(b.title));
    return subjects;
  }

  @override
  Future<void> addSubject(String title) async {
    await _firestore.collection('subjects').add({'title': title});
  }

  @override
  Future<void> deleteSubject(String id) async {
    await _firestore.collection('subjects').doc(id).delete();
  }

  // ---- Предмет у группы: group_subjects/{id} ----
  @override
  Future<List<GroupSubject>> getGroupSubjects(String group) async {
    final snapshot = await _firestore
        .collection('group_subjects')
        .where('group', isEqualTo: group)
        .get();
    return snapshot.docs
        .map((doc) => GroupSubject.fromMap(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<List<GroupSubject>> getGroupSubjectsForTeacher(
      String teacherUid) async {
    final snapshot = await _firestore
        .collection('group_subjects')
        .where('teacherUid', isEqualTo: teacherUid)
        .get();
    return snapshot.docs
        .map((doc) => GroupSubject.fromMap(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<void> addGroupSubject(GroupSubject groupSubject) async {
    await _firestore.collection('group_subjects').add(groupSubject.toMap());
  }

  @override
  Future<void> deleteGroupSubject(String id) async {
    await _firestore.collection('group_subjects').doc(id).delete();
  }
}
