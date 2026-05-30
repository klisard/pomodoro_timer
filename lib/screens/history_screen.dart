import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../models/session_record.dart';
import '../providers/history_provider.dart';
import '../providers/settings_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    final settings = context.watch<SettingsProvider>().settings;
    final color = kThemePresets[settings.themeIndex].pomodoro;

    return Scaffold(
      backgroundColor: const Color(0xFF12121F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12121F),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Stats & History',
            style:
                TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (history.records.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              color: Colors.white38,
              onPressed: () => _confirmClear(context, history),
            ),
        ],
      ),
      body: history.records.isEmpty
          ? _empty()
          : ListView(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 8),
              children: [
                _statsRow(history, color, settings.dailyGoal),
                const SizedBox(height: 20),
                _sectionHeader('Today'),
                ..._buildDaySection(history.todayRecords, color),
                if (history.records
                    .any((r) => !history.todayRecords.contains(r))) ...[
                  const SizedBox(height: 12),
                  _sectionHeader('Earlier'),
                  ..._buildDaySection(
                    history.records
                        .where((r) => !history.todayRecords.contains(r))
                        .toList(),
                    color,
                  ),
                ],
                const SizedBox(height: 40),
              ],
            ),
    );
  }

  Widget _statsRow(
      HistoryProvider history, Color color, int dailyGoal) {
    return Row(
      children: [
        _statCard('🍅', 'Today',
            '${history.dailyCount}/$dailyGoal', color),
        const SizedBox(width: 10),
        _statCard('🔥', 'Streak',
            '${history.streakCurrent} days', color),
        const SizedBox(width: 10),
        _statCard('🏆', 'All-time',
            '${history.totalCompleted}', color),
      ],
    );
  }

  Widget _statCard(String emoji, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    color: Colors.white38, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDaySection(
      List<SessionRecord> records, Color color) {
    if (records.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Text('No sessions yet',
              style: TextStyle(color: Colors.white24, fontSize: 13)),
        )
      ];
    }
    return records.map((r) => _sessionTile(r, color)).toList();
  }

  Widget _sessionTile(SessionRecord r, Color color) {
    final isPomodoro = r.mode == TimerMode.pomodoro;
    final modeColor = isPomodoro
        ? color
        : r.mode == TimerMode.shortBreak
            ? const Color(0xFF27AE60)
            : const Color(0xFF2980B9);

    final time =
        '${r.startTime.hour.toString().padLeft(2, '0')}:${r.startTime.minute.toString().padLeft(2, '0')}';
    final durMins = r.duration.inMinutes;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(kModeEmoji[r.mode]!,
              style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.taskLabel.isEmpty
                      ? kModeLabels[r.mode]!
                      : r.taskLabel,
                  style: TextStyle(
                    color: r.taskLabel.isEmpty
                        ? Colors.white60
                        : Colors.white,
                    fontSize: 14,
                    fontWeight: r.taskLabel.isEmpty
                        ? FontWeight.normal
                        : FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (r.taskLabel.isNotEmpty)
                  Text(kModeLabels[r.mode]!,
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(time,
                  style: const TextStyle(
                      color: Colors.white38, fontSize: 12)),
              Text('${durMins}m',
                  style: TextStyle(
                      color: modeColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5),
        ),
      );

  Widget _empty() => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🍅', style: TextStyle(fontSize: 48)),
            SizedBox(height: 16),
            Text('No sessions yet',
                style: TextStyle(
                    color: Colors.white38,
                    fontSize: 16,
                    fontWeight: FontWeight.w500)),
            SizedBox(height: 6),
            Text('Complete your first focus session\nto see it here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white24, fontSize: 13)),
          ],
        ),
      );

  Future<void> _confirmClear(
      BuildContext context, HistoryProvider history) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear all history?',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
            'This will permanently delete all session records and reset your streak.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel',
                  style: TextStyle(color: Colors.white38))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear',
                  style: TextStyle(color: Color(0xFFE74C3C)))),
        ],
      ),
    );
    if (confirmed == true) await history.clearAll();
  }
}
