// lib/features/quests/models/quest.dart
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';

enum QuestPriority {
  low,
  medium,
  high,
}

class Quest {
  /// folderId квеста, лежащего на первом экране, а не в папке.
  static const String rootFolderId = '';

  final String id;
  String title;
  QuestPriority priority;
  String notes;
  List<QuestChecklistItem> checklist;

  /// Квест отмечен выполненным.
  bool isCompleted;

  /// Папка квеста; [rootFolderId] — первый экран «Квестов», без папки.
  final String folderId;

  /// Теги: «здоровье», «финансы», «развитие».
  final List<String> tags;

  /// Номер квеста — короткий уникальный идентификатор «Q-12». Выдаётся
  /// хранилищем по порядку и не повторяется, даже после удаления.
  final int? number;

  /// «Q-12»; пусто, пока номер не выдан.
  String get code => number == null ? '' : 'Q-$number';
  final DateTime createdAt;
  DateTime? updatedAt;

  Quest({
    required this.id,
    required this.title,
    this.priority = QuestPriority.medium,
    this.notes = '',
    this.checklist = const [],
    this.isCompleted = false,
    required this.folderId,
    this.tags = const [],
    this.number,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'priority': priority.name,
        'notes': notes,
        'checklist': checklist.map((e) => e.toJson()).toList(),
        'isCompleted': isCompleted,
        'folderId': folderId,
        if (tags.isNotEmpty) 'tags': tags,
        if (number != null) 'number': number,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory Quest.fromJson(Map<String, dynamic> json) {
    final priorityString = json['priority'] as String? ?? 'medium';
    QuestPriority priority;
    switch (priorityString) {
      case 'high':
        priority = QuestPriority.high;
        break;
      case 'low':
        priority = QuestPriority.low;
        break;
      case 'medium':
      default:
        priority = QuestPriority.medium;
        break;
    }

    return Quest(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: priority,
      notes: json['notes'] as String? ?? '',
      checklist: (json['checklist'] as List<dynamic>?)
              ?.map((e) => QuestChecklistItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      isCompleted: json['isCompleted'] as bool? ?? false,
      folderId: json['folderId'] as String? ?? rootFolderId,
      tags: [
        for (final t in json['tags'] as List<dynamic>? ?? const [])
          if (t is String) t,
      ],
      number: (json['number'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Quest copyWith({
    String? id,
    String? title,
    QuestPriority? priority,
    String? notes,
    List<QuestChecklistItem>? checklist,
    bool? isCompleted,
    String? folderId,
    List<String>? tags,
    int? number,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Quest(
      id: id ?? this.id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      notes: notes ?? this.notes,
      checklist: checklist ?? this.checklist,
      isCompleted: isCompleted ?? this.isCompleted,
      folderId: folderId ?? this.folderId,
      tags: tags ?? this.tags,
      number: number ?? this.number,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Получает процент выполнения чеклиста
  double get checklistProgress {
    if (checklist.isEmpty) return 0.0;
    final completed = checklist.where((item) => item.isCompleted).length;
    return completed / checklist.length;
  }
}

/// Тег без лишних пробелов и «#» в начале: « #Здоровье » → «Здоровье».
String normalizeQuestTag(String tag) =>
    tag.trim().replaceFirst(RegExp(r'^#+'), '').trim();

