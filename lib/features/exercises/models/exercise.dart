// lib/features/exercises/models/exercise.dart
//
// Упражнение из каталога (Архив → «Упражнения»): название, описание
// (как делать, сколько повторов) и теги («спина», «растяжка»).
// Упражнения добавляются в рутины (по id) и прямо в «Поток».

/// Результат упражнения за день: «20», «3×15», «40 кг».
class ExerciseResult {
  const ExerciseResult({required this.day, required this.value});

  /// День, `yyyy-MM-dd`.
  final String day;
  final String value;

  Map<String, dynamic> toJson() => {'day': day, 'value': value};

  static ExerciseResult? fromJson(Object? json) {
    if (json is! Map) return null;
    final day = json['day'];
    final value = json['value'];
    return day is String && value is String
        ? ExerciseResult(day: day, value: value)
        : null;
  }
}

/// Ход результатов: «20 → 25 → 30» (последние [last]).
String exerciseProgress(Exercise e, {int last = 6}) {
  final values = [for (final r in e.results) r.value];
  final tail = values.length > last
      ? values.sublist(values.length - last)
      : values;
  return tail.join(' → ');
}

class Exercise {
  final String id;
  final String name;
  final String description;
  final List<String> tags;

  /// Результаты по порядку дней (старые сверху).
  final List<ExerciseResult> results;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Exercise({
    required this.id,
    required this.name,
    this.description = '',
    this.tags = const [],
    this.results = const [],
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (description.isNotEmpty) 'description': description,
    if (tags.isNotEmpty) 'tags': tags,
    if (results.isNotEmpty) 'results': [for (final r in results) r.toJson()],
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
    results: [
      for (final r in json['results'] as List<dynamic>? ?? const [])
        if (ExerciseResult.fromJson(r) case final result?) result,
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
    List<ExerciseResult>? results,
    DateTime? updatedAt,
  }) => Exercise(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    tags: tags ?? this.tags,
    results: results ?? this.results,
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
