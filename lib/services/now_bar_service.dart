import 'package:flutter/services.dart';

/// Bridges Dart → native TimerDisplayService (Kotlin foreground service).
///
/// TimerDisplayService owns the rich Now Bar / foreground notification.
/// It reads timer state directly from SharedPreferences every second,
/// so Dart only needs to tell it when to start and stop.
class NowBarService {
  NowBarService._();
  static final instance = NowBarService._();

  static const _ch = MethodChannel('com.example.pomodoro/now_bar');

  Future<void> startDisplay() async {
    try {
      await _ch.invokeMethod<void>('startDisplay');
    } on PlatformException {
      // Non-Android or emulator without the service — ignore.
    }
  }

  Future<void> stopDisplay() async {
    try {
      await _ch.invokeMethod<void>('stopDisplay');
    } on PlatformException {
      // ignore
    }
  }
}
