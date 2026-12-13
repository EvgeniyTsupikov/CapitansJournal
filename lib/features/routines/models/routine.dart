// lib/features/routines/models/routine.dart
//
// Рутины — то, что делается регулярно: «Физические упражнения»
// (шаги: отжимания, приседания, наклоны), «Почистить зубы».
// Рутины лежат в папках (папки вкладываются друг в друга) или прямо на
// первом экране библиотеки. Из рутин собираются комплексы («Утренняя
// рутина»), а рутины и комплексы добавляются в «Поток» — план дня.

/// Папка рутин. [parentId] — папка, внутри которой она лежит; null —
/// первый экран библиотеки.
class RoutineFolder {
  final String id;
  final String name;
  final String? parentId;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const RoutineFolder({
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
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };

  factory RoutineFolder.fromJson(Map<String, dynamic> json) => RoutineFolder(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    parentId: json['parentId'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: _date(json['updatedAt']),
  );

  RoutineFolder copyWith({
    String? name,
    String? Function()? parentId,
    DateTime? updatedAt,
  }) => RoutineFolder(
    id: id,
    name: name ?? this.name,
    parentId: parentId == null ? this.parentId : parentId(),
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// Рутина: название и шаги («отжимания», «приседания»).
class Routine {
  /// folderId рутины, лежащей на первом экране библиотеки.
  static const String rootFolderId = '';

  final String id;
  final String title;
  final List<String> steps;

  /// Упражнения из каталога по порядку (id; удалённые пропускаются).
  /// Идут после шагов.
  final List<String> exerciseIds;

  /// Дни недели, когда рутина сама попадает в «Поток»: 1 — понедельник …
  /// 7 — воскресенье; пусто — по расписанию не добавляется.
  final List<int> weekdays;
  final String folderId;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Routine({
    required this.id,
    required this.title,
    this.steps = const [],
    this.exerciseIds = const [],
    this.weekdays = const [],
    this.folderId = rootFolderId,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    if (steps.isNotEmpty) 'steps': steps,
    if (exerciseIds.isNotEmpty) 'exerciseIds': exerciseIds,
    if (weekdays.isNotEmpty) 'weekdays': weekdays,
    'folderId': folderId,
    'createdAt': createdAt.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };

  factory Routine.fromJson(Map<String, dynamic> json) => Routine(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    steps: _strings(json['steps']),
    exerciseIds: _strings(json['exerciseIds']),
    weekdays: [
      for (final d in json['weekdays'] as List<dynamic>? ?? const [])
        if (d is int && d >= 1 && d <= 7) d,
    ],
    folderId: json['folderId'] as String? ?? rootFolderId,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: _date(json['updatedAt']),
  );

  Routine copyWith({
    String? title,
    List<String>? steps,
    List<String>? exerciseIds,
    List<int>? weekdays,
    String? folderId,
    DateTime? updatedAt,
  }) => Routine(
    id: id,
    title: title ?? this.title,
    steps: steps ?? this.steps,
    exerciseIds: exerciseIds ?? this.exerciseIds,
    weekdays: weekdays ?? this.weekdays,
    folderId: folderId ?? this.folderId,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// Комплекс — рутины в нужном порядке: «Утренняя рутина» = «Физические
/// упражнения» + «Йога: сурья намаскар».
class RoutineComplex {
  final String id;
  final String name;

  /// Рутины комплекса по порядку (id; удалённые пропускаются при показе).
  final List<String> routineIds;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const RoutineComplex({
    required this.id,
    required this.name,
    this.routineIds = const [],
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'routineIds': routineIds,
    'createdAt': createdAt.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };

  factory RoutineComplex.fromJson(Map<String, dynamic> json) => RoutineComplex(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    routineIds: _strings(json['routineIds']),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: _date(json['updatedAt']),
  );

  RoutineComplex copyWith({
    String? name,
    List<String>? routineIds,
    DateTime? updatedAt,
  }) => RoutineComplex(
    id: id,
    name: name ?? this.name,
    routineIds: routineIds ?? this.routineIds,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// Шаги из текста: по строке на шаг, пустые строки и «- » в начале
/// убираются.
List<String> parseRoutineSteps(String text) => [
  for (final line in text.split('\n'))
    if (line.trim().replaceFirst(RegExp(r'^[-•*]\s*'), '').trim()
        case final step when step.isNotEmpty)
      step,
];

List<String> _strings(Object? value) => [
  for (final v in value as List<dynamic>? ?? const [])
    if (v is String) v,
];

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;
