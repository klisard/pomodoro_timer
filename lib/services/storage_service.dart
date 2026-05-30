import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../models/app_settings.dart';
import '../models/session_record.dart';

class StorageService {
  StorageService._();
  static final instance = StorageService._();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  AppSettings loadSettings() {
    final s = _prefs.getString(kPrefSettings);
    if (s == null) return AppSettings.defaults();
    try {
      return AppSettings.fromJsonString(s);
    } catch (_) {
      return AppSettings.defaults();
    }
  }

  Future<void> saveSettings(AppSettings s) =>
      _prefs.setString(kPrefSettings, s.toJsonString());

  // ── History ───────────────────────────────────────────────────────────────

  List<SessionRecord> loadHistory() {
    final s = _prefs.getString(kPrefHistory);
    if (s == null) return [];
    try {
      return SessionRecord.listFromJsonString(s);
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<SessionRecord> records) =>
      _prefs.setString(kPrefHistory, SessionRecord.listToJsonString(records));

  Future<void> clearHistory() => _prefs.remove(kPrefHistory);

  // ── Daily progress ────────────────────────────────────────────────────────

  ({int count, String date}) loadDailyProgress() {
    final date = _prefs.getString(kPrefDailyDate) ?? '';
    final count = _prefs.getInt(kPrefDailyCount) ?? 0;
    return (count: count, date: date);
  }

  Future<void> saveDailyProgress(int count, String date) async {
    await _prefs.setInt(kPrefDailyCount, count);
    await _prefs.setString(kPrefDailyDate, date);
  }

  // ── Streak ────────────────────────────────────────────────────────────────

  ({int current, int best, String lastDate}) loadStreak() {
    final s = _prefs.getString(kPrefStreak);
    if (s == null) return (current: 0, best: 0, lastDate: '');
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      return (
        current: m['current'] as int? ?? 0,
        best: m['best'] as int? ?? 0,
        lastDate: m['lastDate'] as String? ?? '',
      );
    } catch (_) {
      return (current: 0, best: 0, lastDate: '');
    }
  }

  Future<void> saveStreak(int current, int best, String lastDate) =>
      _prefs.setString(
        kPrefStreak,
        jsonEncode({'current': current, 'best': best, 'lastDate': lastDate}),
      );

  // ── Background timer shared state (read by service isolate) ───────────────

  Future<void> saveBgTimerState({
    required DateTime endTime,
    required int modeIndex,
    required String task,
    required bool running,
    int totalSeconds = 1500,
    int color = 0xFFE74C3C,
  }) async {
    await _prefs.setInt(kPrefEndTime, endTime.millisecondsSinceEpoch);
    await _prefs.setInt(kPrefBgMode, modeIndex);
    await _prefs.setString(kPrefBgTask, task);
    await _prefs.setBool(kPrefBgRunning, running);
    await _prefs.setInt(kPrefBgTotalSeconds, totalSeconds);
    await _prefs.setInt(kPrefBgColor, color);
  }

  Future<void> clearBgTimerState() async {
    await _prefs.remove(kPrefEndTime);
    await _prefs.remove(kPrefBgMode);
    await _prefs.remove(kPrefBgTask);
    await _prefs.setBool(kPrefBgRunning, false);
  }

  int? getBgEndTime() => _prefs.getInt(kPrefEndTime);
  int getBgMode() => _prefs.getInt(kPrefBgMode) ?? 0;
  String getBgTask() => _prefs.getString(kPrefBgTask) ?? '';
  bool getBgRunning() => _prefs.getBool(kPrefBgRunning) ?? false;
}
