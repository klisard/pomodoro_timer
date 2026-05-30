import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro_timer/constants.dart';

void main() {
  test('Default durations are correct', () {
    expect(kDefaultDurations[TimerMode.pomodoro], 25 * 60);
    expect(kDefaultDurations[TimerMode.shortBreak], 5 * 60);
    expect(kDefaultDurations[TimerMode.longBreak], 15 * 60);
  });

  test('Theme presets are populated', () {
    expect(kThemePresets.length, 6);
    for (final t in kThemePresets) {
      expect(t.name, isNotEmpty);
    }
  });
}
