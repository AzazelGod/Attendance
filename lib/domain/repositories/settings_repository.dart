abstract interface class SettingsRepository {
  Future<bool> readDarkMode();
  Future<void> writeDarkMode(bool enabled);
}
