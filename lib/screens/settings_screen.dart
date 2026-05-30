import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../models/app_settings.dart';
import '../providers/settings_provider.dart';
import '../providers/timer_provider.dart';
import '../services/audio_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _draft;

  @override
  void initState() {
    super.initState();
    _draft = context.read<SettingsProvider>().settings;
  }

  bool get _isDefault {
    return TimerMode.values
            .every((m) => _draft.durations[m] == kDefaultDurations[m]) &&
        !_draft.autoStart &&
        _draft.dailyGoal == kDefaultDailyGoal &&
        _draft.soundType == SoundType.bell &&
        _draft.volume == 0.8 &&
        _draft.keepScreenOn == true &&
        _draft.notificationsEnabled == true &&
        _draft.themeIndex == 0;
  }

  Future<void> _save() async {
    final sp = context.read<SettingsProvider>();
    final tp = context.read<TimerProvider>();
    await sp.update(_draft);
    tp.updateSettings(_draft);
    if (mounted) Navigator.pop(context);
  }

  void _resetAll() {
    setState(() => _draft = AppSettings.defaults());
  }

  String _fmtMins(int seconds) => '${seconds ~/ 60} min';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12121F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12121F),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Settings',
            style:
                TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save',
                style: TextStyle(
                    color: Color(0xFFE74C3C),
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        children: [
          // ── Durations ───────────────────────────────────────────────────
          _section('Timer Durations'),
          ...TimerMode.values.map((m) => _durationTile(m)),
          const SizedBox(height: 20),

          // ── Behavior ────────────────────────────────────────────────────
          _section('Behavior'),
          _card(children: [
            _toggle(
              icon: Icons.autorenew_rounded,
              label: 'Auto-start next session',
              sub: 'Automatically starts the next timer when one ends',
              value: _draft.autoStart,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(autoStart: v)),
            ),
            _divider(),
            _stepper(
              icon: Icons.flag_rounded,
              label: 'Daily goal',
              sub: '${_draft.dailyGoal} focus sessions per day',
              value: _draft.dailyGoal,
              min: 1,
              max: 20,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(dailyGoal: v)),
            ),
          ]),
          const SizedBox(height: 20),

          // ── Sound ────────────────────────────────────────────────────────
          _section('Sound'),
          _card(children: [
            _soundPicker(),
            _divider(),
            _volumeSlider(),
          ]),
          const SizedBox(height: 20),

          // ── Display ──────────────────────────────────────────────────────
          _section('Display & Theme'),
          _card(children: [
            _toggle(
              icon: Icons.screen_lock_portrait_rounded,
              label: 'Keep screen on',
              sub: 'Prevent screen from sleeping while timer runs',
              value: _draft.keepScreenOn,
              onChanged: (v) =>
                  setState(() => _draft = _draft.copyWith(keepScreenOn: v)),
            ),
            _divider(),
            _themePicker(),
          ]),
          const SizedBox(height: 20),

          // ── Notifications ─────────────────────────────────────────────────
          _section('Notifications & Background'),
          _card(children: [
            _toggle(
              icon: Icons.notifications_rounded,
              label: 'Session notifications',
              sub: 'Show alert when a session finishes (works in background)',
              value: _draft.notificationsEnabled,
              onChanged: (v) => setState(
                  () => _draft = _draft.copyWith(notificationsEnabled: v)),
            ),
          ]),
          const SizedBox(height: 28),

          // ── Reset all ─────────────────────────────────────────────────────
          AnimatedOpacity(
            opacity: _isDefault ? 0.35 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: OutlinedButton.icon(
              onPressed: _isDefault ? null : _resetAll,
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Reset all to defaults'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white60,
                side: const BorderSide(color: Colors.white24),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // ── Duration tile ─────────────────────────────────────────────────────────

  Widget _durationTile(TimerMode mode) {
    final color = kThemePresets[_draft.themeIndex].colorFor(mode);
    final range = kDurationRanges[mode]!;
    final currentMins = _draft.durations[mode]! ~/ 60;
    final isDefault = _draft.durations[mode] == kDefaultDurations[mode];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                  width: 9, height: 9,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 9),
              Text(kModeLabels[mode]!,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _fmtMins(_draft.durations[mode]!),
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ),
              if (!isDefault) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => setState(() {
                    final d = Map.of(_draft.durations);
                    d[mode] = kDefaultDurations[mode]!;
                    _draft = _draft.copyWith(durations: d);
                  }),
                  child: const Tooltip(
                    message: 'Reset to default',
                    child: Icon(Icons.restart_alt_rounded,
                        size: 17, color: Colors.white30),
                  ),
                ),
              ],
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: color,
              inactiveTrackColor: color.withValues(alpha: 0.15),
              thumbColor: color,
              overlayColor: color.withValues(alpha: 0.15),
              trackHeight: 3,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: currentMins.toDouble(),
              min: range.min.toDouble(),
              max: range.max.toDouble(),
              divisions: range.max - range.min,
              onChanged: (v) {
                final d = Map.of(_draft.durations);
                d[mode] = v.round() * 60;
                setState(() => _draft = _draft.copyWith(durations: d));
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${range.min}m',
                  style:
                      const TextStyle(color: Colors.white24, fontSize: 10)),
              Text('${range.max}m',
                  style:
                      const TextStyle(color: Colors.white24, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Sound picker ──────────────────────────────────────────────────────────

  Widget _soundPicker() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.music_note_rounded,
                size: 18, color: Colors.white54),
            const SizedBox(width: 10),
            const Text('Alert sound',
                style: TextStyle(color: Colors.white, fontSize: 14)),
          ]),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: SoundType.values.map((s) {
              final selected = _draft.soundType == s;
              return GestureDetector(
                onTap: () {
                  setState(() => _draft = _draft.copyWith(soundType: s));
                  AudioService.instance.play(s, _draft.volume);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFE74C3C)
                        : const Color(0xFF2A2A3E),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFFE74C3C)
                          : Colors.white12,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        kSoundLabels[s]!,
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.white54,
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                      if (s != SoundType.silent) ...[
                        const SizedBox(width: 5),
                        Icon(
                          Icons.play_circle_outline_rounded,
                          size: 14,
                          color: selected ? Colors.white70 : Colors.white30,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── Volume slider ─────────────────────────────────────────────────────────

  Widget _volumeSlider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          const Icon(Icons.volume_down_rounded,
              size: 18, color: Colors.white54),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                activeTrackColor: const Color(0xFFE74C3C),
                inactiveTrackColor: Colors.white12,
                thumbColor: const Color(0xFFE74C3C),
                overlayColor:
                    const Color(0xFFE74C3C).withValues(alpha: 0.15),
                trackHeight: 3,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 7),
              ),
              child: Slider(
                value: _draft.volume,
                min: 0,
                max: 1,
                divisions: 10,
                onChanged: (v) =>
                    setState(() => _draft = _draft.copyWith(volume: v)),
              ),
            ),
          ),
          const Icon(Icons.volume_up_rounded,
              size: 18, color: Colors.white54),
        ],
      ),
    );
  }

  // ── Theme picker ──────────────────────────────────────────────────────────

  Widget _themePicker() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.palette_rounded,
                size: 18, color: Colors.white54),
            const SizedBox(width: 10),
            const Text('Color theme',
                style: TextStyle(color: Colors.white, fontSize: 14)),
          ]),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(kThemePresets.length, (i) {
              final t = kThemePresets[i];
              final selected = _draft.themeIndex == i;
              return GestureDetector(
                onTap: () =>
                    setState(() => _draft = _draft.copyWith(themeIndex: i)),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [t.pomodoro, t.shortBreak, t.longBreak],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color:
                              selected ? Colors.white : Colors.transparent,
                          width: 2.5,
                        ),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: t.pomodoro.withValues(alpha: 0.5),
                                  blurRadius: 8,
                                )
                              ]
                            : [],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(t.name,
                        style: TextStyle(
                          fontSize: 9,
                          color:
                              selected ? Colors.white : Colors.white38,
                        )),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Reusable helpers ──────────────────────────────────────────────────────

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5),
        ),
      );

  Widget _card({required List<Widget> children}) => Container(
        margin: const EdgeInsets.only(bottom: 0),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(children: children),
      );

  Widget _divider() =>
      const Divider(height: 1, color: Colors.white10, indent: 52);

  Widget _toggle({
    required IconData icon,
    required String label,
    required String sub,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.white54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14)),
                  Text(sub,
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 11)),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: const Color(0xFFE74C3C),
              activeTrackColor: const Color(0xFFE74C3C).withValues(alpha: 0.5),
            ),
          ],
        ),
      );

  Widget _stepper({
    required IconData icon,
    required String label,
    required String sub,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.white54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14)),
                  Text(sub,
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 11)),
                ],
              ),
            ),
            Row(
              children: [
                _stepBtn(
                    Icons.remove_rounded,
                    value > min ? () => onChanged(value - 1) : null),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('$value',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                ),
                _stepBtn(
                    Icons.add_rounded,
                    value < max ? () => onChanged(value + 1) : null),
              ],
            ),
          ],
        ),
      );

  Widget _stepBtn(IconData icon, VoidCallback? onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: onTap != null
                ? const Color(0xFF2A2A3E)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon,
              size: 18,
              color: onTap != null ? Colors.white60 : Colors.white12),
        ),
      );
}
