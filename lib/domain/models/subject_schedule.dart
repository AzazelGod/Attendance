class SubjectSchedule {
  final String titleSubject;
  final String typeActivity;
  final String fullNameTeacher;
  final String group;
  final String subgroup;
  final int numberAudit;
  final DateTime classTime;
  final String id;
  final String teacherUid;

  const SubjectSchedule({
    required this.titleSubject,
    required this.typeActivity,
    required this.fullNameTeacher,
    required this.group,
    required this.subgroup,
    required this.numberAudit,
    required this.classTime,
    this.id = '',
    this.teacherUid = '',
  });

  // Заполнение из документа schedules/{id}
  static SubjectSchedule fromMap(Map<String, dynamic> doc, {String id = ''}) {
    return SubjectSchedule(
      titleSubject: doc['titleSubject'] ?? '',
      typeActivity: doc['typeActivity'] ?? '',
      fullNameTeacher: doc['fullNameTeacher'] ?? '',
      group: doc['group'] ?? '',
      subgroup: doc['subgroup'] ?? '',
      numberAudit: doc['numberAudit'] ?? 0,
      classTime: DateTime.parse(doc['classTime']),
      id: id,
      teacherUid: doc['teacherUid'] ?? '',
    );
  }
}
