import 'dart:ui' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../constants.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    // Create channels BEFORE the background service tries to call
    // startForeground() — Android 14+ throws if the channel doesn't exist yet.
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    // TimerDisplayService rich foreground channel (shown in shade + Now Bar)
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        kNotifChannelFg,
        'Pomodoro Timer',
        description: 'Live countdown in the notification shade and Now Bar',
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
        showBadge: false,
      ),
    );

    // flutter_background_service hidden channel (keeps Dart isolate alive, invisible to user)
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        kNotifChannelBgHidden,
        'Pomodoro Background',
        description: 'Internal background service',
        importance: Importance.none,
        playSound: false,
        enableVibration: false,
        showBadge: false,
      ),
    );

    // Completion alert channel  (high importance = heads-up + sound)
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        kNotifChannelComplete,
        'Session Complete',
        description: 'Fired when a Pomodoro session finishes',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      ),
    );

    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  /// Shows an immediate "session complete" notification.
  Future<void> showCompletionNotification({
    required TimerMode mode,
    required String taskLabel,
  }) async {
    if (!_initialized) return;
    final isPomodoro = mode == TimerMode.pomodoro;
    final title = isPomodoro
        ? '🍅 Focus session complete!'
        : '${kModeEmoji[mode]} Break over!';
    final body = isPomodoro
        ? (taskLabel.isEmpty
            ? 'Great work! Time for a break.'
            : '"$taskLabel" done! Take a break.')
        : 'Ready to focus again?';

    await _plugin.show(
      kNotifCompleteId,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          kNotifChannelComplete,
          'Session Complete',
          channelDescription:
              'Fired when a Pomodoro session finishes',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          color: isPomodoro
              ? const Color(0xFFE74C3C)
              : const Color(0xFF27AE60),
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBadge: false,
        ),
      ),
    );
  }

  Future<void> cancelAll() => _plugin.cancelAll();
  Future<void> cancel(int id) => _plugin.cancel(id);
}
