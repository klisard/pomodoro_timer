import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../constants.dart';
import '../models/session_record.dart';
import '../models/app_settings.dart';
import '../services/audio_service.dart';
import '../services/background_timer_service.dart';
import '../services/notification_service.dart';
import '../services/now_bar_service.dart';
import '../services/storage_service.dart';

class TimerProvider extends ChangeNotifier with WidgetsBindingObserver {
  // ── State ─────────────────────────────────────────────────────────────────

  TimerMode _mode = TimerMode.pomodoro;
  int _secondsLeft = kDefaultDurations[TimerMode.pomodoro]!;
  bool _isRunning = false;
  int _completedPomodoros = 0;
  String _taskLabel = '';
  DateTime? _sessionStart;
  DateTime? _endTime;

  AppSettings _settings = AppSettings.defaults();

  // Callback so providers can talk to HistoryProvider without BuildContext
  Future<void> Function(SessionRecord)? onSessionComplete;

  // ── Getters ───────────────────────────────────────────────────────────────

  TimerMode get mode => _mode;
  int get secondsLeft => _secondsLeft;
  bool get isRunning => _isRunning;
  int get completedPomodoros => _completedPomodoros;
  String get taskLabel => _taskLabel;

  double get progress =>
      _secondsLeft / (_settings.durations[_mode] ?? kDefaultDurations[_mode]!);

  String get timeString {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  Timer? _uiTimer;
  StreamSubscription? _bgTickSub;
  StreamSubscription? _bgCompleteSub;

  TimerProvider() {
    WidgetsBinding.instance.addObserver(this);
    _listenToBackground();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _uiTimer?.cancel();
    _bgTickSub?.cancel();
    _bgCompleteSub?.cancel();
    super.dispose();
  }

  void updateSettings(AppSettings s) {
    _settings = s;
    if (!_isRunning) {
      _secondsLeft = s.durations[_mode]!;
      notifyListeners();
    }
    _applyWakelock();
  }

  // ── App lifecycle ─────────────────────────────────────────────────────────

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncFromBackground();
    }
  }

  void _syncFromBackground() {
    if (!_isRunning || _endTime == null) return;
    final remaining = _endTime!.difference(DateTime.now());
    if (remaining.isNegative) {
      _handleComplete();
    } else {
      _secondsLeft = remaining.inSeconds;
      notifyListeners();
    }
  }

  // ── Background service listener ───────────────────────────────────────────

  void _listenToBackground() {
    _bgTickSub = BackgroundTimerService.instance.onTick.listen((data) {
      if (data == null) return;
      // UI already ticks on its own; background tick is a fallback sync
    });

    _bgCompleteSub =
        BackgroundTimerService.instance.onComplete.listen((data) {
      if (!_isRunning) return; // UI already handled it
      _handleComplete();
    });
  }

  // ── Controls ──────────────────────────────────────────────────────────────

  void setMode(TimerMode mode) {
    _stopAll();
    _mode = mode;
    _secondsLeft = _settings.durations[mode]!;
    _taskLabel = '';
    notifyListeners();
  }

  void setTask(String task) {
    _taskLabel = task;
  }

  void toggle() {
    HapticFeedback.lightImpact();
    _isRunning ? _pause() : _start();
  }

  void reset() {
    _stopAll();
    _secondsLeft = _settings.durations[_mode]!;
    _sessionStart = null;
    _endTime = null;
    notifyListeners();
  }

  void skip() => _handleComplete();

  // ── Internal ──────────────────────────────────────────────────────────────

  Future<void> _start() async {
    _sessionStart ??= DateTime.now();
    _endTime = DateTime.now().add(Duration(seconds: _secondsLeft));

    final totalSecs = _settings.durations[_mode]!;

    // Persist state — read by both flutter_background_service and TimerDisplayService
    await StorageService.instance.saveBgTimerState(
      endTime:      _endTime!,
      modeIndex:    _mode.index,
      task:         _taskLabel,
      running:      true,
      totalSeconds: totalSecs,
      color:        _currentColor.toARGB32(),
    );

    // Dart background isolate — detects completion, fires alert notification
    await BackgroundTimerService.instance.start();

    // Native TimerDisplayService — owns the rich foreground notification + Now Bar
    await NowBarService.instance.startDisplay();

    _isRunning = true;
    _applyWakelock();
    _startUiTimer();
    notifyListeners();
  }

  void _pause() {
    _uiTimer?.cancel();
    _isRunning = false;
    BackgroundTimerService.instance.pause();
    NowBarService.instance.stopDisplay();
    StorageService.instance.saveBgTimerState(
      endTime: _endTime ?? DateTime.now(),
      modeIndex: _mode.index,
      task: _taskLabel,
      running: false,
    );
    _applyWakelock();
    notifyListeners();
  }

  void _stopAll() {
    _uiTimer?.cancel();
    _isRunning = false;
    BackgroundTimerService.instance.stop();
    StorageService.instance.clearBgTimerState();
    NowBarService.instance.stopDisplay();
    _applyWakelock();
  }

  void _startUiTimer() {
    _uiTimer?.cancel();
    _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isRunning || _endTime == null) return;
      final remaining = _endTime!.difference(DateTime.now());
      if (remaining.inSeconds <= 0) {
        _handleComplete();
      } else {
        _secondsLeft = remaining.inSeconds;
        notifyListeners();
      }
    });
  }

  Future<void> _handleComplete() async {
    final wasRunning = _isRunning;
    _stopAll();
    _secondsLeft = 0;

    HapticFeedback.heavyImpact();

    // Play sound
    if (_settings.soundType != SoundType.silent) {
      await AudioService.instance.play(_settings.soundType, _settings.volume);
    }

    // Show notification (covers background case too)
    if (_settings.notificationsEnabled) {
      await NotificationService.instance.showCompletionNotification(
        mode: _mode,
        taskLabel: _taskLabel,
      );
    }

    // Record session
    if (wasRunning && _sessionStart != null) {
      final record = SessionRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        startTime: _sessionStart!,
        endTime: DateTime.now(),
        mode: _mode,
        taskLabel: _taskLabel,
        completed: true,
      );
      await onSessionComplete?.call(record);
      if (_mode == TimerMode.pomodoro) _completedPomodoros++;
    }

    _sessionStart = null;
    _endTime = null;
    notifyListeners();

    // Auto-start next session
    if (_settings.autoStart) {
      final nextMode = _nextMode();
      await Future.delayed(const Duration(milliseconds: 600));
      setMode(nextMode);
      await _start();
    }
  }

  TimerMode _nextMode() {
    if (_mode != TimerMode.pomodoro) return TimerMode.pomodoro;
    // Every 4 pomodoros → long break
    return (_completedPomodoros % 4 == 3)
        ? TimerMode.longBreak
        : TimerMode.shortBreak;
  }

  /// Returns the current mode colour from the default (Classic) theme.
  /// NowBarService needs a dart:ui Color — settings aren't available here.
  Color get _currentColor {
    switch (_mode) {
      case TimerMode.pomodoro:   return const Color(0xFFE74C3C);
      case TimerMode.shortBreak: return const Color(0xFF27AE60);
      case TimerMode.longBreak:  return const Color(0xFF2980B9);
    }
  }

  void _applyWakelock() {
    if (_settings.keepScreenOn && _isRunning) {
      WakelockPlus.enable();
    } else {
      WakelockPlus.disable();
    }
  }
}
