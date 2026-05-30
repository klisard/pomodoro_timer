import 'dart:convert';
import '../constants.dart';

class SessionRecord {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final TimerMode mode;
  final String taskLabel;
  final bool completed;

  const SessionRecord({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.mode,
    required this.taskLabel,
    required this.completed,
  });

  Duration get duration => endTime.difference(startTime);

  Map<String, dynamic> toJson() => {
        'id': id,
        'startTime': startTime.millisecondsSinceEpoch,
        'endTime': endTime.millisecondsSinceEpoch,
        'mode': mode.index,
        'taskLabel': taskLabel,
        'completed': completed,
      };

  factory SessionRecord.fromJson(Map<String, dynamic> json) => SessionRecord(
        id: json['id'] as String,
        startTime: DateTime.fromMillisecondsSinceEpoch(
            json['startTime'] as int),
        endTime: DateTime.fromMillisecondsSinceEpoch(
            json['endTime'] as int),
        mode: TimerMode.values[json['mode'] as int],
        taskLabel: json['taskLabel'] as String? ?? '',
        completed: json['completed'] as bool? ?? true,
      );

  static List<SessionRecord> listFromJsonString(String s) {
    final list = jsonDecode(s) as List;
    return list
        .map((e) => SessionRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static String listToJsonString(List<SessionRecord> records) =>
      jsonEncode(records.map((r) => r.toJson()).toList());
}
