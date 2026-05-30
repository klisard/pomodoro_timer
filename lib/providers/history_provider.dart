import 'package:flutter/foundation.dart';
import '../constants.dart';
import '../models/session_record.dart';
import '../services/storage_service.dart';

class HistoryProvider extends ChangeNotifier {
  List<SessionRecord> _records = [];
  int _dailyCount = 0;
  String _dailyDate = '';
  int _streakCurrent = 0;
  int _streakBest = 0;
  String _streakLastDate = '';

  List<SessionRecord> get records => List.unmodifiable(_records);
  int get dailyCount => _dailyCount;
  int get streakCurrent => _streakCurrent;
  int get streakBest => _streakBest;

  /// Today's date as yyyy-MM-dd
  static String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2,'0')}-${n.day.toString().padLeft(2,'0')}';
  }

  static String _yesterday() {
    final n = DateTime.now().subtract(const Duration(days: 1));
    return '${n.year}-${n.month.toString().padLeft(2,'0')}-${n.day.toString().padLeft(2,'0')}';
  }

  HistoryProvider() {
    _records = StorageService.instance.loadHistory();
    final dp = StorageService.instance.loadDailyProgress();
    final today = _today();
    if (dp.date == today) {
      _dailyCount = dp.count;
    }
    _dailyDate = today;

    final streak = StorageService.instance.loadStreak();
    _streakCurrent = streak.current;
    _streakBest = streak.best;
    _streakLastDate = streak.lastDate;
  }

  /// Call this whenever a Focus session completes.
  Future<void> addSession(SessionRecord record) async {
    _records.insert(0, record);
    if (_records.length > 500) _records = _records.sublist(0, 500);
    await StorageService.instance.saveHistory(_records);

    if (record.mode == TimerMode.pomodoro && record.completed) {
      final today = _today();
      if (_dailyDate != today) {
        _dailyCount = 0;
        _dailyDate = today;
      }
      _dailyCount++;
      await StorageService.instance.saveDailyProgress(_dailyCount, today);
      await _updateStreak(today);
    }

    notifyListeners();
  }

  Future<void> _updateStreak(String today) async {
    if (_streakLastDate == today) return; // already counted today

    if (_streakLastDate == _yesterday()) {
      _streakCurrent++;
    } else if (_streakLastDate != today) {
      _streakCurrent = 1;
    }
    if (_streakCurrent > _streakBest) _streakBest = _streakCurrent;
    _streakLastDate = today;
    await StorageService.instance
        .saveStreak(_streakCurrent, _streakBest, _streakLastDate);
  }

  Future<void> clearAll() async {
    _records = [];
    _dailyCount = 0;
    _streakCurrent = 0;
    _streakBest = 0;
    _streakLastDate = '';
    await StorageService.instance.clearHistory();
    await StorageService.instance.saveDailyProgress(0, '');
    await StorageService.instance.saveStreak(0, 0, '');
    notifyListeners();
  }

  // ── Stats helpers ─────────────────────────────────────────────────────────

  int get totalCompleted =>
      _records.where((r) => r.completed && r.mode == TimerMode.pomodoro).length;

  List<SessionRecord> get todayRecords {
    final today = _today();
    return _records.where((r) {
      final d = r.startTime;
      final ds = '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
      return ds == today;
    }).toList();
  }
}
