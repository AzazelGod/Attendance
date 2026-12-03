import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/catalog_repository.dart';
import 'package:attendance_check/domain/models/subject.dart';
import 'package:flutter/foundation.dart';

class AdminSubjectsViewModel extends ViewModel {
  final CatalogRepository _catalog;
  List<Subject> _subjects = [];
  bool _isLoading = true;

  AdminSubjectsViewModel(this._catalog) {
    load();
  }

  List<Subject> get subjects => _subjects;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _subjects = await _catalog.getSubjects();
    } catch (e) {
      debugPrint('Ошибка при загрузке предметов: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> addSubject(String raw) async {
    final title = raw.trim();
    if (title.isEmpty) return 'Введите название';
    if (_subjects.any((s) => s.title.toLowerCase() == title.toLowerCase())) {
      return 'Такой предмет уже есть';
    }
    try {
      await _catalog.addSubject(title);
      await load();
      return null;
    } catch (e) {
      return 'Не удалось добавить: $e';
    }
  }

  Future<void> deleteSubject(Subject subject) async {
    await _catalog.deleteSubject(subject.id);
    await load();
  }
}
