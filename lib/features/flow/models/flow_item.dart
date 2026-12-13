// lib/features/flow/models/flow_item.dart
//
// Пункт «Потока» — плана на день: рутина, рутина из комплекса или
// просто задача. Название и шаги копируются при добавлении, поэтому
// прошлые дни не меняются, если рутину потом переименуют или удалят.

class FlowItem {
  final String id;

  /// День, `yyyy-MM-dd`.
  final String day;
  final String title;
  final List<String> steps;

  /// Из какой рутины; null — задача, написанная прямо в потоке.
  final String? routineId;

  /// Из какого комплекса (и его название на момент добавления).
  final String? complexId;
  final String? complexName;

  final bool done;
  final DateTime? doneAt;

  /// Шаги свёрнуты (нажатие на пункт сворачивает и разворачивает их).
  final bool collapsed;
  final DateTime createdAt;

  const FlowItem({
    required this.id,
    required this.day,
    required this.title,
    this.steps = const [],
    this.routineId,
    this.exerciseId,
    this.questId,
    this.complexId,
    this.complexName,
    this.done = false,
    this.doneAt,
    this.collapsed = false,
    required this.createdAt,
  });

  /// Упражнение из каталога, добавленное в день само по себе.
  final String? exerciseId;

  /// Квест, в который превратилась задача (задача и квест — одно и то же:
  /// название и отметка берутся из квеста).
  final String? questId;

  /// Задача — не рутина и не упражнение.
  bool get isTask => routineId == null && exerciseId == null;

  bool get isExercise => exerciseId != null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'day': day,
    'title': title,
    if (steps.isNotEmpty) 'steps': steps,
    if (routineId != null) 'routineId': routineId,
    if (exerciseId != null) 'exerciseId': exerciseId,
    if (questId != null) 'questId': questId,
    if (complexId != null) 'complexId': complexId,
    if (complexName != null) 'complexName': complexName,
    'done': done,
    if (doneAt != null) 'doneAt': doneAt!.toIso8601String(),
    if (collapsed) 'collapsed': true,
    'createdAt': createdAt.toIso8601String(),
  };

  factory FlowItem.fromJson(Map<String, dynamic> json) => FlowItem(
    id: json['id'] as String,
    day: json['day'] as String,
    title: json['title'] as String? ?? '',
    steps: [
      for (final s in json['steps'] as List<dynamic>? ?? const [])
        if (s is String) s,
    ],
    routineId: json['routineId'] as String?,
    exerciseId: json['exerciseId'] as String?,
    questId: json['questId'] as String?,
    complexId: json['complexId'] as String?,
    complexName: json['complexName'] as String?,
    done: json['done'] as bool? ?? false,
    doneAt: json['doneAt'] is String
        ? DateTime.tryParse(json['doneAt'] as String)
        : null,
    collapsed: json['collapsed'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  /// Отмечен / снят: время отметки ставится или убирается.
  FlowItem toggled(DateTime now) =>
      _copy(done: !done, doneAt: () => done ? null : now);

  FlowItem withTitle(String title) => _copy(title: title);

  /// Отметка как у квеста (без смены времени, если уже совпадает).
  FlowItem withDoneSameAs(bool value) =>
      done == value ? this : toggled(doneAt ?? DateTime.now());

  /// Привязка к квесту.
  FlowItem withQuest(String questId) => FlowItem(
    id: id,
    day: day,
    title: title,
    steps: steps,
    routineId: routineId,
    exerciseId: exerciseId,
    questId: questId,
    complexId: complexId,
    complexName: complexName,
    done: done,
    doneAt: doneAt,
    collapsed: collapsed,
    createdAt: createdAt,
  );

  /// Шаги свёрнуты / развёрнуты.
  FlowItem withCollapsed(bool collapsed) => _copy(collapsed: collapsed);

  FlowItem _copy({
    String? title,
    bool? done,
    DateTime? Function()? doneAt,
    bool? collapsed,
  }) => FlowItem(
    id: id,
    day: day,
    title: title ?? this.title,
    steps: steps,
    routineId: routineId,
    exerciseId: exerciseId,
    questId: questId,
    complexId: complexId,
    complexName: complexName,
    done: done ?? this.done,
    doneAt: doneAt == null ? this.doneAt : doneAt(),
    collapsed: collapsed ?? this.collapsed,
    createdAt: createdAt,
  );
}
