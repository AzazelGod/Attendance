abstract interface class AttendanceRepository {
  Future<void> saveMarks(String group, String subject, DateTime classTime,
      Map<String, String> changes);
  Future<Map<String, String>> loadMarks(String group, String subject,
      DateTime classTime, Iterable<String> emails);
}
