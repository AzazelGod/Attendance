import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/catalog_repository.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/models/discipline.dart';
import 'package:attendance_check/domain/models/user_app.dart';
import 'package:flutter/foundation.dart';

class DisciplinesViewModel extends ViewModel {
  final UserRepository _usersRepository;
  final CatalogRepository _catalog;
  String _userGroup = '';
  late List<Discipline> _disciplines;
  bool _isLoading = true;

  DisciplinesViewModel(this._usersRepository, this._catalog) {
    _disciplines = [];
    getDisciplines();
  }

  Future<void> getDisciplines() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Предметы берутся из привязок group_subjects:
      // студенту — по его группе, преподавателю — те, что он ведёт
      final user = await _usersRepository.currentProfile() ?? UserApp();
      _userGroup = user.group;
      final groupSubjects = user.isTeacher
          ? await _catalog.getGroupSubjectsForTeacher(user.uid)
          : await _catalog.getGroupSubjects(_userGroup);
      _disciplines = groupSubjects.map((gs) {
        return Discipline(
          title: user.isTeacher
              ? '${gs.subjectTitle} (${gs.group})'
              : gs.subjectTitle,
          hours: gs.hours,
          assessmentType: gs.assessmentType,
        );
      }).toList();
    } catch (e) {
      debugPrint('Ошибка при загрузке дисциплин: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Discipline> get disciplines => _disciplines;
  bool get isLoading => _isLoading;
}
