// lib/features/quests/models/quest_checklist_item.dart
import 'package:flutter_test_logger/features/quests/models/quest.dart';

class QuestChecklistItem {
  final String id;
  String text;
  bool isCompleted;

  /// Срок подзадачи — день (без времени); null — без срока.
  final DateTime? dueDate;

  QuestChecklistItem({
    required this.id,
    required this.text,
    this.isCompleted = false,
    DateTime? dueDate,
  }) : dueDate = dueDate == null ? null : questDay(dueDate);

  /// Срок прошёл, а подзадача не выполнена. [today] — для тестов.
  bool isOverdue([DateTime? today]) =>
      !isCompleted &&
      dueDate != null &&
      dueDate!.isBefore(questDay(today ?? DateTime.now()));

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'isCompleted': isCompleted,
    if (dueDate != null) 'dueDate': questDayKey(dueDate!),
  };

  factory QuestChecklistItem.fromJson(Map<String, dynamic> json) =>
      QuestChecklistItem(
        id: json['id'] as String,
        text: json['text'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
        dueDate: DateTime.tryParse(json['dueDate'] as String? ?? ''),
      );

  QuestChecklistItem copyWith({
    String? id,
    String? text,
    bool? isCompleted,
    DateTime? Function()? dueDate,
  }) {
    return QuestChecklistItem(
      id: id ?? this.id,
      text: text ?? this.text,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate == null ? this.dueDate : dueDate(),
    );
  }
}
