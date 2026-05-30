import 'package:flutter/material.dart';

// ── Enums ────────────────────────────────────────────────────────────────────

enum TimerMode { pomodoro, shortBreak, longBreak }

enum SoundType { bell, chime, digital, soft, alert, silent }

// ── Defaults ─────────────────────────────────────────────────────────────────

const Map<TimerMode, int> kDefaultDurations = {
  TimerMode.pomodoro: 25 * 60,
  TimerMode.shortBreak: 5 * 60,
  TimerMode.longBreak: 15 * 60,
};

const int kDefaultDailyGoal = 8;

// ── Labels & display ──────────────────────────────────────────────────────────

const Map<TimerMode, String> kModeLabels = {
  TimerMode.pomodoro: 'Focus',
  TimerMode.shortBreak: 'Short Break',
  TimerMode.longBreak: 'Long Break',
};

const Map<TimerMode, String> kModeEmoji = {
  TimerMode.pomodoro: '🍅',
  TimerMode.shortBreak: '☕',
  TimerMode.longBreak: '🌴',
};

const Map<SoundType, String> kSoundLabels = {
  SoundType.bell: 'Bell',
  SoundType.chime: 'Chime',
  SoundType.digital: 'Digital',
  SoundType.soft: 'Soft',
  SoundType.alert: 'Alert',
  SoundType.silent: 'Silent',
};

const Map<TimerMode, ({int min, int max})> kDurationRanges = {
  TimerMode.pomodoro: (min: 1, max: 60),
  TimerMode.shortBreak: (min: 1, max: 30),
  TimerMode.longBreak: (min: 1, max: 60),
};

// ── Theme presets ─────────────────────────────────────────────────────────────

class AppThemePreset {
  final String name;
  final Color pomodoro;
  final Color shortBreak;
  final Color longBreak;

  const AppThemePreset({
    required this.name,
    required this.pomodoro,
    required this.shortBreak,
    required this.longBreak,
  });

  Color colorFor(TimerMode mode) => switch (mode) {
        TimerMode.pomodoro => pomodoro,
        TimerMode.shortBreak => shortBreak,
        TimerMode.longBreak => longBreak,
      };
}

const List<AppThemePreset> kThemePresets = [
  AppThemePreset(
    name: 'Classic',
    pomodoro: Color(0xFFE74C3C),
    shortBreak: Color(0xFF27AE60),
    longBreak: Color(0xFF2980B9),
  ),
  AppThemePreset(
    name: 'Sunset',
    pomodoro: Color(0xFFFF6B35),
    shortBreak: Color(0xFFFFBE0B),
    longBreak: Color(0xFF9B5DE5),
  ),
  AppThemePreset(
    name: 'Ocean',
    pomodoro: Color(0xFF00B4D8),
    shortBreak: Color(0xFF48CAE4),
    longBreak: Color(0xFF0077B6),
  ),
  AppThemePreset(
    name: 'Forest',
    pomodoro: Color(0xFF52B788),
    shortBreak: Color(0xFF95D5B2),
    longBreak: Color(0xFF2D6A4F),
  ),
  AppThemePreset(
    name: 'Rose',
    pomodoro: Color(0xFFE63946),
    shortBreak: Color(0xFFFF6B9D),
    longBreak: Color(0xFFC77DFF),
  ),
  AppThemePreset(
    name: 'Mono',
    pomodoro: Color(0xFFE0E0E0),
    shortBreak: Color(0xFF9E9E9E),
    longBreak: Color(0xFF616161),
  ),
];

// ── SharedPreferences keys ────────────────────────────────────────────────────

const kPrefSettings = 'settings_v1';
const kPrefHistory = 'history_v1';
const kPrefStreak = 'streak_v1';
const kPrefDailyDate = 'daily_date';
const kPrefDailyCount = 'daily_count';

// Background service shared-state keys (read by service isolate)
const kPrefEndTime = 'bg_end_time';
const kPrefBgMode = 'bg_mode';
const kPrefBgTask = 'bg_task';
const kPrefBgRunning = 'bg_running';

// Notification IDs
const kNotifForegroundId = 888;   // TimerDisplayService – rich Now Bar notification
const kNotifBgServiceId = 889;    // flutter_background_service – hidden placeholder
const kNotifCompleteId = 890;     // session-complete alert

// Notification channels
const kNotifChannelFg = 'pomodoro_fg';          // TimerDisplayService (IMPORTANCE_LOW)
const kNotifChannelBgHidden = 'pomodoro_bg';    // flutter_background_service (IMPORTANCE_NONE)
const kNotifChannelComplete = 'pomodoro_complete';

// Extra SharedPreferences keys (read by TimerDisplayService in Kotlin)
const kPrefBgTotalSeconds = 'bg_total_seconds';
const kPrefBgColor = 'bg_color';
