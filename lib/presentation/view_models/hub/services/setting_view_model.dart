import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/settings_repository.dart';

class SettingViewModel extends ViewModel {
  final SettingsRepository _settings;
  late bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  SettingViewModel(this._settings) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    _isDarkMode = await _settings.readDarkMode();
    notifyListeners();
  }

  Future<void> updateTheme() async {
    _isDarkMode = !_isDarkMode;
    await _settings.writeDarkMode(_isDarkMode);
    notifyListeners();
  }
}
