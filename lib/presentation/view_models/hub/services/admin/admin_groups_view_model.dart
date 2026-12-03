import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/catalog_repository.dart';
import 'package:attendance_check/utils/validator.dart';
import 'package:flutter/foundation.dart';

class AdminGroupsViewModel extends ViewModel {
  final CatalogRepository _catalog;
  List<String> _groups = [];
  bool _isLoading = true;

  AdminGroupsViewModel(this._catalog) {
    load();
  }

  List<String> get groups => _groups;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _groups = await _catalog.getGroups();
    } catch (e) {
      debugPrint('Ошибка при загрузке групп: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Возвращает текст ошибки или null, если группа добавлена
  Future<String?> addGroup(String raw) async {
    final name = raw.trim().toUpperCase();
    final error = Validator.validateGroup(name);
    if (error != null) return error;
    try {
      final added = await _catalog.addGroup(name);
      if (!added) return 'Группа $name уже есть';
      await load();
      return null;
    } catch (e) {
      return 'Не удалось добавить группу: $e';
    }
  }

  Future<void> deleteGroup(String name) async {
    await _catalog.deleteGroup(name);
    await load();
  }
}
