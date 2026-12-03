import 'package:attendance_check/domain/repositories/attendance_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreAttendanceRepository implements AttendanceRepository {
  final FirebaseFirestore _firestore;

  FirestoreAttendanceRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> _marks(
      String group, String subject, DateTime classTime) {
    final date = classTime.toString().split(' ').first.replaceAll('-', ' ');
    return _firestore
        .collection('magazine')
        .doc(group)
        .collection(subject)
        .doc(date)
        .collection(classTime.toString());
  }

  @override
  Future<void> saveMarks(String group, String subject, DateTime classTime,
      Map<String, String> changes) async {
    final marks = _marks(group, subject, classTime);
    final entries = changes.entries.toList();
    for (var offset = 0; offset < entries.length; offset += 400) {
      final batch = _firestore.batch();
      for (final entry in entries.skip(offset).take(400)) {
        final ref = marks.doc(entry.key);
        if (entry.value.isEmpty) {
          batch.delete(ref);
        } else {
          batch.set(ref, {'status': entry.value});
        }
      }
      await batch.commit();
    }
  }

  @override
  Future<Map<String, String>> loadMarks(String group, String subject,
      DateTime classTime, Iterable<String> emails) async {
    final marks = _marks(group, subject, classTime);
    final entries = await Future.wait(emails.map((email) async {
      final doc = await marks.doc(email).get();
      return MapEntry(email, doc.data()?['status'] as String? ?? '');
    }));
    return Map.fromEntries(entries);
  }
}
