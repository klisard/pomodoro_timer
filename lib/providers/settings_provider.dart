import 'package:flutter/foundation.dart';
import '../models/app_settings.dart';
import '../services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  late AppSettings _settings;

  AppSettings get settings => _settings;

  SettingsProvider() {
    _settings = StorageService.instance.loadSettings();
  }

  Future<void> update(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await StorageService.instance.saveSettings(updated);
  }
}
