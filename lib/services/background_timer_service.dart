import 'dart:async';
import 'dart:ui';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

// ── Public API ────────────────────────────────────────────────────────────────

class BackgroundTimerService {
  BackgroundTimerService._();
  static final instance = BackgroundTimerService._();

  final _service = FlutterBackgroundService();

  Future<void> init() async {
    await _service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: kNotifChannelBgHidden,
        initialNotificationTitle: '',
        initialNotificationContent: '',
        foregroundServiceNotificationId: kNotifBgServiceId,
        foregroundServiceTypes: [AndroidForegroundType.dataSync],
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: _onStart,
        onBackground: _onIosBackground,
      ),
    );
  }

  Future<void> start() async {
    final running = await _service.isRunning();
    if (!running) await _service.startService();
    _service.invoke('start');
  }

  Future<void> pause() => Future(() => _service.invoke('pause'));
  Future<void> resume() => Future(() => _service.invoke('resume'));

  Future<void> stop() async {
    _service.invoke('stop');
  }

  /// Stream of tick events: {'secondsLeft': int}
  Stream<Map<String, dynamic>?> get onTick =>
      _service.on('tick');

  /// Stream fired once when the background timer completes
  Stream<Map<String, dynamic>?> get onComplete =>
      _service.on('bgComplete');

  Future<bool> get isRunning => _service.isRunning();
}

// ── Service isolate entry point ───────────────────────────────────────────────

@pragma('vm:entry-point')
Future<bool> _onIosBackground(ServiceInstance service) async {
  return true;
}

@pragma('vm:entry-point')
void _onStart(ServiceInstance service) async {
  // Required to use plugins from isolate
  DartPluginRegistrant.ensureInitialized();

  // Init local notifications inside the service isolate for bg completion alert
  final notifPlugin = FlutterLocalNotificationsPlugin();
  await notifPlugin.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ),
  );

  Timer? ticker;
  bool paused = false;

  // NowBarManager (Kotlin) owns the foreground notification visuals.
  // This isolate only fires completion alerts + tick events.

  Future<void> showCompletionNotif(String modeStr, String task) async {
    final mode = TimerMode.values[int.parse(modeStr)];
    final isPomodoro = mode == TimerMode.pomodoro;
    final title = isPomodoro ? '🍅 Focus session complete!' : '${kModeEmoji[mode]} Break over!';
    final body = isPomodoro
        ? (task.isEmpty ? 'Great work! Time for a break.' : '"$task" done!')
        : 'Ready to focus again?';

    await notifPlugin.show(
      kNotifCompleteId,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          kNotifChannelComplete,
          'Session Complete',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
        iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
      ),
    );
  }

  void startTicking() {
    ticker?.cancel();
    ticker = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (paused) return;

      final prefs = await SharedPreferences.getInstance();
      final endTimeMs = prefs.getInt(kPrefEndTime);
      final modeStr = (prefs.getInt(kPrefBgMode) ?? 0).toString();
      final task = prefs.getString(kPrefBgTask) ?? '';
      final isRunning = prefs.getBool(kPrefBgRunning) ?? false;

      if (!isRunning || endTimeMs == null) {
        ticker?.cancel();
        return;
      }

      final remaining = DateTime.fromMillisecondsSinceEpoch(endTimeMs)
          .difference(DateTime.now());

      if (remaining.isNegative || remaining.inSeconds <= 0) {
        ticker?.cancel();
        await showCompletionNotif(modeStr, task);
        service.invoke('bgComplete', {'mode': modeStr, 'task': task});
        return;
      }

      service.invoke('tick', {'secondsLeft': remaining.inSeconds});
    });
  }

  // ── Event handlers ────────────────────────────────────────────────────────

  service.on('start').listen((_) => startTicking());
  service.on('pause').listen((_) => paused = true);
  service.on('resume').listen((_) {
    paused = false;
    if (ticker == null || !(ticker?.isActive ?? false)) startTicking();
  });
  service.on('stop').listen((_) {
    ticker?.cancel();
    service.stopSelf();
  });

  startTicking();
}
