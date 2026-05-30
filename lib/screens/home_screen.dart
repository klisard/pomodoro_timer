import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../providers/timer_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/history_provider.dart';
import 'settings_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;
  final _taskCtrl = TextEditingController();
  final _taskFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 1));
    _pulse = Tween<double>(begin: 1.0, end: 1.05).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _taskCtrl.dispose();
    _taskFocus.dispose();
    super.dispose();
  }

  void _syncPulse(bool running) {
    if (running) {
      _pulseCtrl.repeat(reverse: true);
    } else {
      _pulseCtrl.stop();
      _pulseCtrl.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();
    final settings = context.watch<SettingsProvider>().settings;
    final history = context.watch<HistoryProvider>();
    final theme = kThemePresets[settings.themeIndex];
    final color = theme.colorFor(timer.mode);

    _syncPulse(timer.isRunning);

    return Scaffold(
      backgroundColor: const Color(0xFF12121F),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Column(
            children: [
              // ── Top bar ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const HistoryScreen()),
                      ),
                      icon: const Icon(Icons.bar_chart_rounded),
                      color: Colors.white38,
                      iconSize: 24,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'Pomodoro',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: color,
                              letterSpacing: 2,
                            ),
                          ),
                          if (history.streakCurrent > 0)
                            Text(
                              '🔥 ${history.streakCurrent} day streak',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.white38),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        final wasRunning = timer.isRunning;
                        if (wasRunning) timer.toggle(); // pause
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SettingsScreen()),
                        );
                        if (wasRunning) timer.toggle(); // resume
                      },
                      icon: const Icon(Icons.settings_rounded),
                      color: Colors.white38,
                      iconSize: 24,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // ── Mode selector ─────────────────────────────────────────────
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2E),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: TimerMode.values.map((mode) {
                    final selected = timer.mode == mode;
                    final modeColor = theme.colorFor(mode);
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          context.read<TimerProvider>().setMode(mode);
                          _taskCtrl.clear();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: selected
                                ? modeColor
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(26),
                          ),
                          child: Text(
                            kModeLabels[mode]!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : Colors.white38,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              // ── Task label ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: TextField(
                  controller: _taskCtrl,
                  focusNode: _taskFocus,
                  onChanged: (v) =>
                      context.read<TimerProvider>().setTask(v.trim()),
                  maxLength: 60,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'What are you working on?',
                    hintStyle:
                        const TextStyle(color: Colors.white24, fontSize: 14),
                    counterText: '',
                    prefixIcon: const Icon(Icons.edit_note_rounded,
                        color: Colors.white24, size: 20),
                    filled: true,
                    fillColor: const Color(0xFF1E1E2E),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          BorderSide(color: color.withValues(alpha: 0.5)),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              // ── Timer ring ────────────────────────────────────────────────
              AnimatedBuilder(
                animation: _pulse,
                builder: (_, child) => Transform.scale(
                  scale: timer.isRunning ? _pulse.value : 1.0,
                  child: child,
                ),
                child: SizedBox(
                  width: 260,
                  height: 260,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: timer.progress,
                          strokeWidth: 10,
                          backgroundColor: Colors.white10,
                          valueColor: AlwaysStoppedAnimation(color),
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            timer.timeString,
                            style: const TextStyle(
                              fontSize: 68,
                              fontWeight: FontWeight.w200,
                              color: Colors.white,
                              letterSpacing: 4,
                            ),
                          ),
                          Text(
                            kModeLabels[timer.mode]!,
                            style: TextStyle(
                              fontSize: 13,
                              color: color,
                              letterSpacing: 3,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              // ── Controls ──────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _CircleBtn(
                    icon: Icons.refresh_rounded,
                    onTap: () {
                      context.read<TimerProvider>().reset();
                      _taskCtrl.clear();
                    },
                  ),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: () => context.read<TimerProvider>().toggle(),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 20,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        timer.isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  _CircleBtn(
                    icon: Icons.skip_next_rounded,
                    onTap: () => context.read<TimerProvider>().skip(),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              // ── Daily goal + session dots ─────────────────────────────────
              _DailyGoalBar(
                  color: color,
                  count: history.dailyCount,
                  goal: settings.dailyGoal),
              const SizedBox(height: 12),
              _SessionDots(
                  color: color,
                  completed: timer.completedPomodoros),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onTap,
        icon: Icon(icon),
        iconSize: 28,
        color: Colors.white38,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF1E1E2E),
          fixedSize: const Size(52, 52),
        ),
      );
}

class _DailyGoalBar extends StatelessWidget {
  final Color color;
  final int count;
  final int goal;
  const _DailyGoalBar(
      {required this.color, required this.count, required this.goal});

  @override
  Widget build(BuildContext context) {
    final progress = (count / goal).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily goal',
                style: TextStyle(
                    color: Colors.white38, fontSize: 11, letterSpacing: 1),
              ),
              Text(
                '$count / $goal',
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionDots extends StatelessWidget {
  final Color color;
  final int completed;
  const _SessionDots({required this.color, required this.completed});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('Sessions: ',
            style: TextStyle(color: Colors.white38, fontSize: 13)),
        ...List.generate(4, (i) {
          final filled = completed > 0 && i < (completed % 4 == 0 ? 4 : completed % 4);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Icon(Icons.circle,
                size: 11, color: filled ? color : Colors.white12),
          );
        }),
        const SizedBox(width: 8),
        Text('$completed',
            style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}
