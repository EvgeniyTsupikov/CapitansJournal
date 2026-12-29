// lib/features/quests/models/quest.dart
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';

enum QuestPriority { low, medium, high }

/// Вложение квеста (PDF, чек …): [file] — имя файла в хранилище
/// (`quest_photos`, зашифрованный `.enc`), [name] — как показывать.
/// Сами файлы в JSON и резервные копии не входят.
class QuestAttachment {
  const QuestAttachment({required this.file, required this.name});

  final String file;
  final String name;

  Map<String, dynamic> toJson() => {'file': file, 'name': name};

  static QuestAttachment? fromJson(Object? json) {
    if (json is! Map) return null;
    final file = json['file'];
    final name = json['name'];
    return file is String && name is String
        ? QuestAttachment(file: file, name: name)
        : null;
  }

  @override
  bool operator ==(Object other) =>
      other is QuestAttachment && other.file == file && other.name == name;

  @override
  int get hashCode => Object.hash(file, name);
}

/// Как часто квест повторяется: после выполнения создаётся следующий.
enum QuestRepeat { none, daily, weekly, monthly }

/// Срок следующего экземпляра: [from] + период. Месяц — тот же день
/// следующего месяца (31-е → последний день месяца).
DateTime nextQuestDue(DateTime from, QuestRepeat repeat) {
  switch (repeat) {
    case QuestRepeat.none:
      return from;
    case QuestRepeat.daily:
      return DateTime(from.year, from.month, from.day + 1);
    case QuestRepeat.weekly:
      return DateTime(from.year, from.month, from.day + 7);
    case QuestRepeat.monthly:
      final lastDay = DateTime(from.year, from.month + 2, 0).day;
      return DateTime(
        from.year,
        from.month + 1,
        from.day > lastDay ? lastDay : from.day,
      );
  }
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

  /// Фото квеста: имена файлов в папке `quest_photos` (см. QuestPhotos).
  /// Сами снимки в JSON и резервные копии не входят.
  final List<String> photos;

  /// Повтор: после выполнения создаётся следующий экземпляр.
  final QuestRepeat repeat;

  /// Квесты, от которых этот зависит (id): пока они не выполнены, квест
  /// «заблокирован». Мягкая связь — выполнить можно, но с предупреждением.
  final List<String> blockedBy;

  /// Вложения (PDF, чеки): файлы в том же зашифрованном хранилище, что фото.
  final List<QuestAttachment> attachments;

  /// Номер квеста — короткий уникальный идентификатор «Q-12». Выдаётся
  /// хранилищем по порядку и не повторяется, даже после удаления.
  final int? number;

  /// «Q-12»; пусто, пока номер не выдан.
  String get code => number == null ? '' : 'Q-$number';

  /// Срок — день, к которому квест нужно выполнить (без времени);
  /// null — без срока.
  final DateTime? dueDate;

  /// Когда квест отметили выполненным. Ставит хранилище; у квестов,
  /// выполненных до появления поля, остаётся null — время неизвестно.
  final DateTime? completedAt;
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
    this.photos = const [],
    this.repeat = QuestRepeat.none,
    this.blockedBy = const [],
    this.attachments = const [],
    this.number,
    DateTime? dueDate,
    this.completedAt,
    required this.createdAt,
    this.updatedAt,
  }) : dueDate = dueDate == null ? null : questDay(dueDate);

  /// Срок прошёл, а квест не выполнен. [today] — для тестов.
  bool isOverdue([DateTime? today]) =>
      !isCompleted &&
      dueDate != null &&
      dueDate!.isBefore(questDay(today ?? DateTime.now()));

  /// Срок — сегодня, и квест не выполнен.
  bool isDueToday([DateTime? today]) =>
      !isCompleted &&
      dueDate != null &&
      dueDate == questDay(today ?? DateTime.now());

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'priority': priority.name,
    'notes': notes,
    'checklist': checklist.map((e) => e.toJson()).toList(),
    'isCompleted': isCompleted,
    'folderId': folderId,
    if (tags.isNotEmpty) 'tags': tags,
    if (photos.isNotEmpty) 'photos': photos,
    if (repeat != QuestRepeat.none) 'repeat': repeat.name,
    if (blockedBy.isNotEmpty) 'blockedBy': blockedBy,
    if (attachments.isNotEmpty)
      'attachments': [for (final a in attachments) a.toJson()],
    if (number != null) 'number': number,
    if (dueDate != null) 'dueDate': questDayKey(dueDate!),
    if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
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
      checklist:
          (json['checklist'] as List<dynamic>?)
              ?.map(
                (e) => QuestChecklistItem.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      isCompleted: json['isCompleted'] as bool? ?? false,
      folderId: json['folderId'] as String? ?? rootFolderId,
      tags: [
        for (final t in json['tags'] as List<dynamic>? ?? const [])
          if (t is String) t,
      ],
      photos: [
        for (final p in json['photos'] as List<dynamic>? ?? const [])
          if (p is String) p,
      ],
      repeat: QuestRepeat.values.firstWhere(
        (r) => r.name == json['repeat'],
        orElse: () => QuestRepeat.none,
      ),
      blockedBy: [
        for (final b in json['blockedBy'] as List<dynamic>? ?? const [])
          if (b is String) b,
      ],
      attachments: [
        for (final a in json['attachments'] as List<dynamic>? ?? const [])
          if (QuestAttachment.fromJson(a) case final att?) att,
      ],
      number: (json['number'] as num?)?.toInt(),
      dueDate: DateTime.tryParse(json['dueDate'] as String? ?? ''),
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? ''),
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
    List<String>? photos,
    QuestRepeat? repeat,
    List<String>? blockedBy,
    List<QuestAttachment>? attachments,
    int? number,
    DateTime? Function()? dueDate,
    DateTime? Function()? completedAt,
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
      photos: photos ?? this.photos,
      repeat: repeat ?? this.repeat,
      blockedBy: blockedBy ?? this.blockedBy,
      attachments: attachments ?? this.attachments,
      number: number ?? this.number,
      dueDate: dueDate == null ? this.dueDate : dueDate(),
      completedAt: completedAt == null ? this.completedAt : completedAt(),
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

/// День без времени: срок квеста хранится и сравнивается днями.
DateTime questDay(DateTime d) => DateTime(d.year, d.month, d.day);

/// «2026-12-05» — срок в JSON, без часового пояса.
String questDayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
