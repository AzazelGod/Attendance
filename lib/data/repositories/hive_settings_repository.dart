import 'package:attendance_check/domain/repositories/settings_repository.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveSettingsRepository implements SettingsRepository {
  static const _boxName = 'ThemeBox';
  static const _themeKey = 'ThemeBox';

  @override
  Future<bool> readDarkMode() async {
    final box = await Hive.openBox(_boxName);
    return box.get(_themeKey, defaultValue: false) as bool;
  }

  @override
  Future<void> writeDarkMode(bool enabled) async {
    final box = await Hive.openBox(_boxName);
    await box.put(_themeKey, enabled);
  }
}
