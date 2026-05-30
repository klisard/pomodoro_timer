import 'dart:convert';
import '../constants.dart';

class AppSettings {
  final Map<TimerMode, int> durations;
  final bool autoStart;
  final int dailyGoal;
  final SoundType soundType;
  final double volume;
  final bool keepScreenOn;
  final bool notificationsEnabled;
  final int themeIndex;

  const AppSettings({
    required this.durations,
    this.autoStart = false,
    this.dailyGoal = kDefaultDailyGoal,
    this.soundType = SoundType.bell,
    this.volume = 0.8,
    this.keepScreenOn = true,
    this.notificationsEnabled = true,
    this.themeIndex = 0,
  });

  factory AppSettings.defaults() =>
      AppSettings(durations: Map.of(kDefaultDurations));

  AppSettings copyWith({
    Map<TimerMode, int>? durations,
    bool? autoStart,
    int? dailyGoal,
    SoundType? soundType,
    double? volume,
    bool? keepScreenOn,
    bool? notificationsEnabled,
    int? themeIndex,
  }) =>
      AppSettings(
        durations: durations ?? Map.of(this.durations),
        autoStart: autoStart ?? this.autoStart,
        dailyGoal: dailyGoal ?? this.dailyGoal,
        soundType: soundType ?? this.soundType,
        volume: volume ?? this.volume,
        keepScreenOn: keepScreenOn ?? this.keepScreenOn,
        notificationsEnabled:
            notificationsEnabled ?? this.notificationsEnabled,
        themeIndex: themeIndex ?? this.themeIndex,
      );

  Map<String, dynamic> toJson() => {
        'durations': {
          'pomodoro': durations[TimerMode.pomodoro],
          'shortBreak': durations[TimerMode.shortBreak],
          'longBreak': durations[TimerMode.longBreak],
        },
        'autoStart': autoStart,
        'dailyGoal': dailyGoal,
        'soundType': soundType.index,
        'volume': volume,
        'keepScreenOn': keepScreenOn,
        'notificationsEnabled': notificationsEnabled,
        'themeIndex': themeIndex,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final d = json['durations'] as Map<String, dynamic>?;
    return AppSettings(
      durations: {
        TimerMode.pomodoro:
            d?['pomodoro'] as int? ?? kDefaultDurations[TimerMode.pomodoro]!,
        TimerMode.shortBreak: d?['shortBreak'] as int? ??
            kDefaultDurations[TimerMode.shortBreak]!,
        TimerMode.longBreak:
            d?['longBreak'] as int? ?? kDefaultDurations[TimerMode.longBreak]!,
      },
      autoStart: json['autoStart'] as bool? ?? false,
      dailyGoal: json['dailyGoal'] as int? ?? kDefaultDailyGoal,
      soundType:
          SoundType.values[json['soundType'] as int? ?? 0],
      volume: (json['volume'] as num?)?.toDouble() ?? 0.8,
      keepScreenOn: json['keepScreenOn'] as bool? ?? true,
      notificationsEnabled:
          json['notificationsEnabled'] as bool? ?? true,
      themeIndex: json['themeIndex'] as int? ?? 0,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory AppSettings.fromJsonString(String s) =>
      AppSettings.fromJson(jsonDecode(s) as Map<String, dynamic>);
}
