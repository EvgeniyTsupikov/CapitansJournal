// lib/features/quests/data/quests_store.dart
//
// Папки квестов и квесты: загрузка, сохранение и изменения.
// Хранятся JSON-строками в SharedPreferences (`quest_folders_json`,
// `quests_json`). При первом запуске создаются четыре папки-примера.
// Папки вкладываются друг в друга (`parentId`); квест может лежать и на
// первом экране, без папки (`folderId` = [Quest.rootFolderId]).

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/quests/data/quest_photos.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';
import 'package:flutter_test_logger/core/storage/write_queue.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';

class QuestsStore extends ChangeNotifier {
  QuestsStore({
    JsonListStore<QuestFolder>? folderStorage,
    JsonListStore<Quest>? questStorage,
    this.history,
  }) : _folderStorage = folderStorage ?? defaultFolderStorage,
       _questStorage = questStorage ?? defaultQuestStorage;

  static final JsonListStore<QuestFolder> defaultFolderStorage = DbListStore(
    key: 'quest_folders_json',
    fromJson: QuestFolder.fromJson,
    toJson: (f) => f.toJson(),
  );

  static final JsonListStore<Quest> defaultQuestStorage = DbListStore(
    key: 'quests_json',
    fromJson: Quest.fromJson,
    toJson: (q) => q.toJson(),
  );

  /// Папки, которые создаются при первом запуске.
  static const List<String> defaultFolderNames = [
    'Бытовуха',
    'Дойче квест',
    'Сюжетка',
    'Устойчивое развитие',
  ];

  /// Последний выданный номер квеста (SharedPreferences): номера не
  /// повторяются, даже если квест с самым большим номером удалён.
  static const String lastNumberKey = 'quest_last_number';

  final JsonListStore<QuestFolder> _folderStorage;
  final JsonListStore<Quest> _questStorage;

  List<QuestFolder> _folders = [];
  List<Quest> _quests = [];
  int _lastNumber = 0;

  /// Записи в хранилище — строго по порядку.
  final WriteQueue _writes = WriteQueue();

  /// Журнал действий: создание, правка, выполнение и удаление квестов.
  final ActionLogStore? history;

  void _log(String action, Quest quest) => history?.log(
    action,
    quest.title,
    metadata: {
      'kind': 'quest',
      'id': quest.id,
      if (quest.number != null) 'code': quest.code,
    },
  );

  /// Поля квеста без отметки выполнения и времени правки — чтобы
  /// отличить правку от простой галочки.
  static Map<String, dynamic> _content(Quest q) => q.toJson()
    ..remove('isCompleted')
    ..remove('completedAt')
    ..remove('updatedAt');

  /// Ждёт, пока сохранятся все изменения, сделанные до вызова.
  Future<void> flush() => _writes.idle;

  /// Загружено ли хранилище (до этого папки и квесты пусты).
  bool get isLoaded => _loaded;
  bool _loaded = false;

  /// Папка по умолчанию для задач из «Потока» (id постоянный: переименовали
  /// её — задачи всё равно попадают сюда).
  static const String flowFolderId = 'flow-tasks';

  /// Создаёт папку для задач из «Потока», если её нет (названием [name]).
  /// Возвращает id папки.
  String ensureFlowFolder(String name) {
    if (folderById(flowFolderId) == null) {
      _folders.add(
        QuestFolder(id: flowFolderId, name: name, createdAt: DateTime.now()),
      );
      _saveFolders();
    }
    return flowFolderId;
  }

  List<QuestFolder> get folders => _folders;
  List<Quest> get quests => _quests;

  QuestFolder? folderById(String id) {
    for (final f in _folders) {
      if (f.id == id) return f;
    }
    return null;
  }

  /// Родитель папки; null — верхний уровень (и если родителя уже нет).
  String? _parentOf(QuestFolder folder) {
    final parent = folder.parentId;
    return parent != null && folderById(parent) != null ? parent : null;
  }

  /// Папки внутри [parentId] (null — первый экран) в сохранённом порядке.
  List<QuestFolder> foldersIn(String? parentId) =>
      _folders.where((f) => _parentOf(f) == parentId).toList();

  /// Все папки по дереву: папка, затем вложенные в неё, и так далее.
  List<QuestFolder> get foldersByTree {
    final result = <QuestFolder>[];
    final seen = <String>{};
    void walk(String? parentId) {
      for (final f in foldersIn(parentId)) {
        if (!seen.add(f.id)) continue;
        result.add(f);
        walk(f.id);
      }
    }

    walk(null);
    // Папки в кольце (A внутри B, B внутри A) не теряются.
    for (final f in _folders) {
      if (seen.add(f.id)) result.add(f);
    }
    return result;
  }

  /// Путь папки от верхнего уровня: «Дом / Ремонт».
  String folderPath(String folderId) {
    final names = <String>[];
    final seen = <String>{};
    var folder = folderById(folderId);
    while (folder != null && seen.add(folder.id)) {
      names.insert(0, folder.name);
      final parent = _parentOf(folder);
      folder = parent == null ? null : folderById(parent);
    }
    return names.join(' / ');
  }

  /// Глубина папки: 0 — на первом экране, 1 — внутри такой, и так далее.
  int folderDepth(String folderId) {
    var depth = 0;
    final seen = <String>{};
    var folder = folderById(folderId);
    while (folder != null && seen.add(folder.id)) {
      final parent = _parentOf(folder);
      if (parent == null) break;
      depth++;
      folder = folderById(parent);
    }
    return depth;
  }

  /// Папка и все вложенные в неё (id).
  Set<String> folderWithNested(String folderId) => _withNested(folderId);

  Set<String> _withNested(String folderId) {
    final ids = {folderId};
    var grew = true;
    while (grew) {
      grew = false;
      for (final f in _folders) {
        if (f.parentId != null && ids.contains(f.parentId) && ids.add(f.id)) {
          grew = true;
        }
      }
    }
    return ids;
  }

  /// Теги всех квестов: сначала частые, потом по алфавиту.
  List<String> get allTags {
    final counts = <String, int>{};
    for (final q in _quests) {
      for (final t in q.tags) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
    }
    return counts.keys.toList()..sort((a, b) {
      final byCount = counts[b]!.compareTo(counts[a]!);
      return byCount != 0
          ? byCount
          : a.toLowerCase().compareTo(b.toLowerCase());
    });
  }

  /// Квесты папки в сохранённом порядке.
  List<Quest> questsIn(String folderId) =>
      _quests.where((q) => q.folderId == folderId).toList();

  /// Квестов в папке вместе со всеми вложенными папками.
  int questCount(String folderId) {
    final ids = _withNested(folderId);
    return _quests.where((q) => ids.contains(q.folderId)).length;
  }

  /// Выполненных квестов в папке вместе со всеми вложенными.
  int completedCount(String folderId) {
    final ids = _withNested(folderId);
    return _quests
        .where((q) => ids.contains(q.folderId) && q.isCompleted)
        .length;
  }

  static int _idSeq = 0;

  /// Уникальный id: время в микросекундах, номер по порядку и случайное
  /// число. Раньше было «миллисекунды + случайное 0–999»: две папки,
  /// созданные в одну миллисекунду, могли получить один id (так случайно
  /// падал тест перестановки папок).
  static String generateId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_idSeq++}-'
      '${Random().nextInt(1000)}';

  Future<void>? _lastLoad;

  Future<void> load() => _lastLoad = _load();

  /// Ждёт последнюю начатую загрузку (экран квестов загружает хранилище
  /// сам — тесты ждут её здесь, а не фиксированную паузу).
  Future<void> get lastLoad async => await _lastLoad;

  Future<void> _load() async {
    final folders = await _folderStorage.load();
    if (folders == null) {
      final now = DateTime.now();
      _folders = [
        for (final name in defaultFolderNames)
          QuestFolder(id: generateId(), name: name, createdAt: now),
      ];
      _saveFoldersQuietly();
    } else {
      _folders = folders;
    }
    _quests = await _questStorage.load() ?? [];
    final prefs = await SharedPreferences.getInstance();
    _lastNumber = prefs.getInt(lastNumberKey) ?? 0;
    if (_ensureNumbers()) _saveQuests();
    _loaded = true;
    notifyListeners();
  }

  /// Квест с номером [number] («Q-12» → 12).
  /// Невыполненные квесты, от которых зависит [quest] (удалённые не
  /// считаются).
  List<Quest> unfinishedBlockers(Quest quest) => [
    for (final id in quest.blockedBy)
      for (final q in _quests)
        if (q.id == id && !q.isCompleted) q,
  ];

  /// Квесты, которые зависят от [questId].
  List<Quest> dependentsOf(String questId) => [
    for (final q in _quests)
      if (q.blockedBy.contains(questId)) q,
  ];

  /// Можно ли сделать [candidate] блокирующим для [quest]: не он сам и не
  /// тот, кто (прямо или через цепочку) зависит от [quest] — иначе кольцо.
  bool canBlock(Quest quest, String candidateId) {
    if (candidateId == quest.id) return false;
    final seen = <String>{};
    bool dependsOn(String id) {
      if (id == quest.id) return true;
      if (!seen.add(id)) return false;
      for (final q in _quests) {
        if (q.id == id && q.blockedBy.any(dependsOn)) return true;
      }
      return false;
    }

    return !dependsOn(candidateId);
  }

  Quest? byNumber(int number) {
    for (final q in _quests) {
      if (q.number == number) return q;
    }
    return null;
  }

  int _takeNumber() {
    final biggest = _quests.fold<int>(
      0,
      (m, q) => q.number != null && q.number! > m ? q.number! : m,
    );
    _lastNumber = max(_lastNumber, biggest) + 1;
    final number = _lastNumber;
    _writes.add(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(lastNumberKey, number);
    });
    return _lastNumber;
  }

  /// Выдаёт номера квестам без номера (старым — по дате создания) и
  /// повторам (например, после восстановления копии: номер остаётся у
  /// квеста, который был раньше в списке). true — что-то поменялось.
  bool _ensureNumbers() {
    final used = <int>{};
    final need = <int>[];
    for (var i = 0; i < _quests.length; i++) {
      final n = _quests[i].number;
      if (n == null || n <= 0 || !used.add(n)) need.add(i);
    }
    if (need.isEmpty) return false;
    need.sort((a, b) => _quests[a].createdAt.compareTo(_quests[b].createdAt));
    // Пока не выдали — считаем, что номера у них нет.
    for (final i in need) {
      _quests[i] = Quest.fromJson({..._quests[i].toJson()}..remove('number'));
    }
    for (final i in need) {
      _quests[i] = _quests[i].copyWith(number: _takeNumber());
    }
    return true;
  }

  // ─────────────────────────────────────────────
  // Папки
  // ─────────────────────────────────────────────

  /// Новая папка; [parentId] — внутри какой папки (null — первый экран).
  void addFolder(String name, {String? parentId}) {
    _folders.add(
      QuestFolder(
        id: generateId(),
        name: name,
        parentId: parentId,
        createdAt: DateTime.now(),
      ),
    );
    _saveFolders();
  }

  void renameFolder(String folderId, String name) {
    final index = _folders.indexWhere((f) => f.id == folderId);
    if (index == -1) return;
    _folders[index] = _folders[index].copyWith(
      name: name,
      updatedAt: DateTime.now(),
    );
    _saveFolders();
  }

  /// Удаляет папку вместе с вложенными папками и всеми их квестами.
  void deleteFolder(String folderId) {
    final ids = _withNested(folderId);
    _folders.removeWhere((f) => ids.contains(f.id));
    _quests.removeWhere((q) => ids.contains(q.folderId));
    _saveFolders();
    _saveQuests();
  }

  /// Перестановка папок внутри [parentId]: [newIndex] — итоговая позиция
  /// среди соседних папок (уже с учётом удаления). Остальные папки
  /// остаются на своих местах.
  void moveFolderIn(String? parentId, int oldIndex, int newIndex) {
    final siblings = foldersIn(parentId);
    final ids = {for (final f in siblings) f.id};
    siblings.insert(newIndex, siblings.removeAt(oldIndex));
    var next = 0;
    _folders = [
      for (final f in _folders) ids.contains(f.id) ? siblings[next++] : f,
    ];
    _saveFolders();
  }

  /// [newIndex] — итоговая позиция папки (уже с учётом её удаления).
  void moveFolder(int oldIndex, int newIndex) {
    final folder = _folders.removeAt(oldIndex);
    _folders.insert(newIndex, folder);
    _saveFolders();
  }

  // ─────────────────────────────────────────────
  // Квесты
  // ─────────────────────────────────────────────

  /// Новый квест; номер выдаётся, если его ещё нет.
  void addQuest(Quest quest, {bool log = true}) {
    final n = quest.number;
    final free = n != null && n > 0 && byNumber(n) == null;
    final stamped = _stampCompletion(quest, wasCompleted: false);
    final added = free ? stamped : stamped.copyWith(number: _takeNumber());
    _quests.add(added);
    _saveQuests();
    if (log) _log('create', added);
  }

  /// Заменяет квест с тем же id; если такого нет — ничего не делает.
  void updateQuest(Quest quest) {
    final index = _quests.indexWhere((q) => q.id == quest.id);
    if (index == -1) return;
    final old = _quests[index];
    final stamped = _stampCompletion(quest, wasCompleted: old.isCompleted);
    // Номер не теряется, даже если правка пришла без него.
    final updated = stamped.number == null
        ? stamped.copyWith(number: old.number)
        : stamped;
    final oldContent = _content(old);
    _quests[index] = updated;
    _saveQuests();
    if (jsonEncode(oldContent) != jsonEncode(_content(updated))) {
      _log('edit', updated);
    }
    if (old.isCompleted != updated.isCompleted) {
      _log(updated.isCompleted ? 'complete' : 'uncomplete', updated);
    }
    if (!old.isCompleted &&
        updated.isCompleted &&
        updated.repeat != QuestRepeat.none) {
      addQuest(_nextInstance(updated));
    }
  }

  /// Следующий экземпляр повторяющегося квеста: те же название, папка,
  /// теги и подзадачи (снова не отмечены), срок сдвинут на период от
  /// прежнего срока — а если он уже в прошлом, то от сегодня.
  Quest _nextInstance(Quest done) {
    final today = questDay(DateTime.now());
    final base = done.dueDate ?? today;
    var due = nextQuestDue(base, done.repeat);
    if (!due.isAfter(today)) due = nextQuestDue(today, done.repeat);
    return Quest(
      id: generateId(),
      title: done.title,
      priority: done.priority,
      notes: done.notes,
      checklist: [
        for (final c in done.checklist)
          QuestChecklistItem(id: generateId(), text: c.text),
      ],
      folderId: done.folderId,
      tags: done.tags,
      repeat: done.repeat,
      dueDate: due,
      createdAt: DateTime.now(),
    );
  }

  /// Время выполнения: ставится, когда квест только что отметили,
  /// и снимается, когда отметку убрали. Квест, выполненный раньше
  /// (до появления поля), не получает выдуманного времени.
  static Quest _stampCompletion(Quest quest, {required bool wasCompleted}) {
    if (!quest.isCompleted) {
      return quest.completedAt == null
          ? quest
          : quest.copyWith(completedAt: () => null);
    }
    if (quest.completedAt != null || wasCompleted) return quest;
    return quest.copyWith(completedAt: () => DateTime.now());
  }

  /// Можно ли перенести папку [folderId] в [parentId] (null — первый
  /// экран): нельзя в саму себя и во вложенные в неё — получилось бы кольцо.
  bool canMoveFolder(String folderId, String? parentId) =>
      folderById(folderId) != null &&
      (parentId == null ||
          (folderById(parentId) != null &&
              !_withNested(folderId).contains(parentId)));

  /// Переносит папку со всем содержимым (вложенные папки и квесты идут
  /// следом сами) в [parentId]; null — на первый экран. Среди новых
  /// соседей папка встаёт последней. Недопустимый перенос — ничего.
  void moveFolderTo(String folderId, String? parentId) {
    if (!canMoveFolder(folderId, parentId)) return;
    final index = _folders.indexWhere((f) => f.id == folderId);
    final folder = _folders[index];
    if (_parentOf(folder) == parentId) return;
    _folders
      ..removeAt(index)
      ..add(
        folder.copyWith(parentId: () => parentId, updatedAt: DateTime.now()),
      );
    _saveFolders();
  }

  /// Переносит квест в другую папку ([Quest.rootFolderId] — без папки).
  /// Несуществующая папка — ничего не делает.
  void moveQuest(String questId, String folderId) {
    final index = _quests.indexWhere((q) => q.id == questId);
    if (index == -1) return;
    if (folderId != Quest.rootFolderId && folderById(folderId) == null) return;
    if (_quests[index].folderId == folderId) return;
    _quests[index] = _quests[index].copyWith(
      folderId: folderId,
      updatedAt: DateTime.now(),
    );
    _saveQuests();
  }

  void deleteQuest(String questId) {
    final index = _quests.indexWhere((q) => q.id == questId);
    if (index == -1) return;
    final removed = _quests.removeAt(index);
    _saveQuests();
    _log('delete', removed);
    // Файлы фото удаляются вместе с квестом.
    if (removed.photos.isNotEmpty) {
      QuestPhotos.instance.deleteAll(removed.photos);
    }
    if (removed.attachments.isNotEmpty) {
      QuestPhotos.instance.deleteAll([
        for (final a in removed.attachments) a.file,
      ]);
    }
  }

  /// Заменяет квесты папки новым списком (порядок сохраняется).
  void replaceQuestsIn(String folderId, List<Quest> quests) {
    _quests.removeWhere((q) => q.folderId == folderId);
    _quests.addAll(quests);
    _ensureNumbers();
    _saveQuests();
  }

  void _saveFolders() {
    notifyListeners();
    _saveFoldersQuietly();
  }

  /// Копия списка: в очереди сохраняется состояние на момент изменения.
  void _saveFoldersQuietly() {
    final snapshot = List.of(_folders);
    _writes.add(() => _folderStorage.save(snapshot));
  }

  void _saveQuests() {
    notifyListeners();
    final snapshot = List.of(_quests);
    _writes.add(() => _questStorage.save(snapshot));
  }
}
