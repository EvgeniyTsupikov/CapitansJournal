// lib/features/exercises/models/exercise.dart
//
// Упражнение из каталога (Архив → «Упражнения»): название, описание
// (как делать, сколько повторов) и теги («спина», «растяжка»).
// Упражнения добавляются в рутины (по id) и прямо в «Поток».

class Exercise {
  final String id;
  final String name;
  final String description;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Exercise({
    required this.id,
    required this.name,
    this.description = '',
    this.tags = const [],
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (description.isNotEmpty) 'description': description,
    if (tags.isNotEmpty) 'tags': tags,
    'createdAt': createdAt.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    description: json['description'] as String? ?? '',
    tags: [
      for (final t in json['tags'] as List<dynamic>? ?? const [])
        if (t is String) t,
    ],
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: json['updatedAt'] is String
        ? DateTime.tryParse(json['updatedAt'] as String)
        : null,
  );

  Exercise copyWith({
    String? name,
    String? description,
    List<String>? tags,
    DateTime? updatedAt,
  }) => Exercise(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    tags: tags ?? this.tags,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// Теги из строки «спина, растяжка»: без пустых и повторов (без учёта
/// регистра), «#» в начале убирается.
List<String> parseExerciseTags(String text) {
  final seen = <String>{};
  return [
    for (final part in text.split(RegExp(r'[,;\n]')))
      if (part.trim().replaceFirst(RegExp(r'^#+'), '').trim() case final tag
          when tag.isNotEmpty && seen.add(tag.toLowerCase()))
        tag,
  ];
}
