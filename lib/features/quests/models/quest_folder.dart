// lib/features/quests/models/quest_folder.dart
//
// Папка квестов. [parentId] — папка, внутри которой она лежит; null —
// на первом экране «Квестов».

class QuestFolder {
  final String id;
  String name;

  /// Родительская папка; null — верхний уровень.
  final String? parentId;
  final DateTime createdAt;
  DateTime? updatedAt;

  QuestFolder({
    required this.id,
    required this.name,
    this.parentId,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (parentId != null) 'parentId': parentId,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory QuestFolder.fromJson(Map<String, dynamic> json) => QuestFolder(
        id: json['id'] as String,
        name: json['name'] as String,
        parentId: json['parentId'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
      );

  QuestFolder copyWith({
    String? id,
    String? name,
    String? Function()? parentId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return QuestFolder(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId == null ? this.parentId : parentId(),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

