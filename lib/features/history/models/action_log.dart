// lib/features/history/models/action_log.dart
class ActionLog {
  final String id;
  final String
  action; // 'create', 'edit', 'delete', 'restore', 'change_date', 'change_time',
  // 'complete', 'uncomplete'. У квестов, задач и рутин в [metadata] —
  // 'kind': 'quest' / 'task' / 'routine' и 'id'.
  final String noteText;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata; // Дополнительная информация

  ActionLog({
    required this.id,
    required this.action,
    required this.noteText,
    required this.timestamp,
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'action': action,
    'noteText': noteText,
    'timestamp': timestamp.toIso8601String(),
    'metadata': metadata,
  };

  factory ActionLog.fromJson(Map<String, dynamic> json) => ActionLog(
    id: json['id'],
    action: json['action'],
    noteText: json['noteText'],
    timestamp: DateTime.parse(json['timestamp']),
    metadata: json['metadata'] as Map<String, dynamic>?,
  );
}
