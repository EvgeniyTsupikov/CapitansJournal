// lib/features/export/data/backup_restore.dart
//
// Восстановление из полной копии (`backup/shared_preferences.json` в ZIP
// экспорта). Восстановление ДОБАВЛЯЕТ: из копии берётся то, чего нет
// в приложении; ничего не удаляется, а то, что уже есть, не меняется.
// Поэтому его можно повторять и делать поверх данных, перенесённых вручную.
//
// Как сопоставляется:
//   - записи — дата, время (до минуты) и текст, как при импорте;
//   - корзина — время записи, текст и время удаления;
//   - папки квестов — id, иначе имя (квесты переносятся в папку с тем же
//     именем); квесты, история действий, факты о днях — id;
//   - шаблоны — id; пустой шаблон по умолчанию заполняется из копии;
//   - команды — по названию, значения объединяются по названию на всех
//     уровнях.
// Настройки (тема, язык, вкладки…) — по выбору; они заменяют текущие и
// полностью применяются после перезапуска.
//
// Понимает и старые копии (до базы SQLite): записи в `notes_json`.

import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/commands/data/commands_store.dart';
import 'package:flutter_test_logger/features/commands/models/command.dart';
import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/history/models/action_log.dart';
import 'package:flutter_test_logger/features/import/data/text_import.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';
import 'package:flutter_test_logger/features/templates/data/templates_store.dart';
import 'package:flutter_test_logger/features/templates/models/template.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';
import 'package:flutter_test_logger/features/trash/models/deleted_note.dart';
import 'package:flutter_test_logger/features/security/data/app_lock_store.dart';
import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/exercises/models/exercise.dart';
import 'package:flutter_test_logger/features/inventory/data/inventory_store.dart';
import 'package:flutter_test_logger/features/inventory/models/inventory_item.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/features/supplements/models/slang_entry.dart';
import 'package:flutter_test_logger/features/supplements/data/supplements_store.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';
import 'package:flutter_test_logger/features/export/data/data_category.dart';

/// Разделы копии — в отчёте и на экране восстановления.
enum RestoreSection {
  notes,
  trash,
  questFolders,
  quests,
  templates,
  commands,
  history,
  facts,
  supplementCategories,
  supplements,
  supplementSlang,
  routineFolders,
  routines,
  routineComplexes,
  exercises,
  flow,
  inventory,
  settings,
}

/// Содержимое копии.
class BackupContents {
  const BackupContents({required this.data, this.exportedAt});

  /// `data` из `shared_preferences.json`: ключ → значение.
  final Map<String, Object?> data;
  final DateTime? exportedAt;

  /// Копия из ZIP экспорта; null — в архиве её нет.
  /// [FormatException] — файл копии повреждён.
  static BackupContents? fromZip(Archive archive) {
    final file = archive.findFile(MarkdownExport.backupPath);
    if (file == null) return null;
    return fromJsonText(
      utf8.decode(file.content as List<int>, allowMalformed: true),
    );
  }

  static BackupContents fromJsonText(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } catch (e) {
      throw FormatException('Backup is not JSON: $e');
    }
    if (json is! Map || json['data'] is! Map) {
      throw const FormatException('Backup has no data');
    }
    return BackupContents(
      data: Map<String, Object?>.from(json['data'] as Map),
      exportedAt: DateTime.tryParse('${json['exportedAt']}')?.toLocal(),
    );
  }

  /// Список объектов: в новых копиях — JSON-строка или список.
  List<Map<String, dynamic>> list(String key) {
    var value = data[key];
    if (value is String) {
      try {
        value = jsonDecode(value);
      } catch (_) {
        return const [];
      }
    }
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  /// Записи: актуальные из базы (`active_notes`), в старых копиях —
  /// `notes_json`.
  List<Note> get notes {
    final rows = data.containsKey('active_notes')
        ? list('active_notes')
        : list('notes_json');
    return [
      for (final row in rows)
        if (_tryParse(() => Note.fromJson(row)) case final note?) note,
    ];
  }

  /// Настройки — всё, кроме данных, положения на экране и блокировки
  /// (ПИН-код из старой копии не должен запереть приложение).
  Map<String, Object?> get settings => {
    for (final entry in data.entries)
      if (!_notSettings.contains(entry.key) &&
          !entry.key.endsWith('_json') &&
          !entry.key.startsWith(appLockKeyPrefix) &&
          entry.value != null)
        entry.key: entry.value,
  };

  static const Set<String> _notSettings = {
    'active_notes',
    'day_facts',
    'calendar_month',
    'calendar_scroll_position',
    'notes_scroll_position',
    'last_tab',
    'draft_text',
    'editing_note_state',
    'legacy_notes_migration_completed',
    'welcome_shown',
  };
}

T? _tryParse<T>(T Function() parse) {
  try {
    return parse();
  } catch (_) {
    return null;
  }
}

/// Что добавится из копии; [apply] — записать.
class RestorePlan {
  RestorePlan._(this.contents);

  final BackupContents contents;

  /// В копии / новых — по разделам.
  final Map<RestoreSection, int> inBackup = {};
  final Map<RestoreSection, int> toAdd = {};

  late List<Note> _notes;
  List<DeletedNote>? _trash;
  List<QuestFolder>? _folders;
  List<Quest>? _quests;
  List<Template>? _templates;
  List<Command>? _commands;
  List<ActionLog>? _history;
  List<SupplementCategory>? _supplementCategories;
  List<Supplement>? _supplements;
  List<SlangEntry>? _supplementSlang;
  List<RoutineFolder>? _routineFolders;
  List<Routine>? _routines;
  List<RoutineComplex>? _routineComplexes;
  List<Exercise>? _exercises;
  List<FlowItem>? _flow;
  List<InventoryItem>? _inventory;
  late List<DayFact> _facts;
  late Map<String, Object?> _settings;

  /// Сравнивает копию с тем, что есть сейчас.
  static Future<RestorePlan> build(
    BackupContents contents, {
    required List<Note> currentNotes,
    RestoreStorages storages = const RestoreStorages(),
  }) async {
    final plan = RestorePlan._(contents);

    // Записи.
    final known = {
      for (final n in currentNotes) importKey(n.createdAt, n.text),
    };
    final backupNotes = contents.notes;
    plan._notes = [
      for (final n in backupNotes)
        if (known.add(importKey(n.createdAt, n.text))) n,
    ];
    plan._count(RestoreSection.notes, backupNotes.length, plan._notes.length);

    // Корзина.
    String trashKey(DeletedNote d) =>
        '${importKey(d.note.createdAt, d.note.text)}|'
        '${d.deletedAt.toUtc().toIso8601String()}';
    plan._trash = await _merge(
      plan,
      RestoreSection.trash,
      storages.trash,
      contents.list(TrashStore.defaultStorage.key),
      trashKey,
    );

    // Папки квестов: по id, иначе по имени в той же родительской папке.
    final currentFolders = await storages.questFolders.load() ?? [];
    final backupFolders = _parseAll(
      contents.list(QuestsStore.defaultFolderStorage.key),
      storages.questFolders.fromJson,
    );
    final currentIds = {for (final f in currentFolders) f.id};
    String place(String? parentId, String name) => '${parentId ?? ''}|$name';
    final folderByPlace = {
      for (final f in currentFolders) place(f.parentId, f.name): f.id,
    };
    final backupById = {for (final f in backupFolders) f.id: f};
    // id папки в копии → id папки здесь (свой же, совпавший или новый).
    final folderMap = <String, String>{};
    final newFolders = <QuestFolder>[];
    final resolving = <String>{};
    String? resolve(String? id) {
      if (id == null) return null;
      if (folderMap[id] case final known?) return known;
      if (currentIds.contains(id)) return folderMap[id] = id;
      final f = backupById[id];
      // Родителя нет ни здесь, ни в копии, или папки в кольце — наверх.
      if (f == null || !resolving.add(id)) return null;
      final parent = resolve(f.parentId);
      final key = place(parent, f.name);
      if (folderByPlace[key] case final same?) return folderMap[id] = same;
      newFolders.add(
        parent == f.parentId ? f : f.copyWith(parentId: () => parent),
      );
      folderByPlace[key] = f.id;
      return folderMap[id] = f.id;
    }

    for (final f in backupFolders) {
      resolve(f.id);
    }
    plan._count(
      RestoreSection.questFolders,
      backupFolders.length,
      newFolders.length,
    );
    plan._folders = newFolders.isEmpty
        ? null
        : [...currentFolders, ...newFolders];

    // Квесты: по id, папка — с учётом совпавших по имени.
    final currentQuests = await storages.quests.load() ?? [];
    final questIds = {for (final q in currentQuests) q.id};
    final backupQuests = _parseAll(
      contents.list(QuestsStore.defaultQuestStorage.key),
      storages.quests.fromJson,
    );
    final newQuests = [
      for (final q in backupQuests)
        if (questIds.add(q.id))
          switch (folderMap[q.folderId]) {
            final to? when to != q.folderId => Quest.fromJson({
              ...storages.quests.toJson(q),
              'folderId': to,
            }),
            _ => q,
          },
    ];
    plan._count(RestoreSection.quests, backupQuests.length, newQuests.length);
    plan._quests = newQuests.isEmpty ? null : [...currentQuests, ...newQuests];

    // Шаблоны: по id; пустой шаблон заполняется из копии.
    final currentTemplates = await storages.templates.load() ?? [];
    final backupTemplates = _parseAll(
      contents.list(TemplatesStore.defaultStorage.key),
      storages.templates.fromJson,
    );
    bool isEmpty(Template t) =>
        t.location.isEmpty && t.state.isEmpty && t.practices.isEmpty;
    final templates = [...currentTemplates];
    var templatesAdded = 0;
    for (final t in backupTemplates) {
      final i = templates.indexWhere((c) => c.id == t.id);
      if (i < 0) {
        templates.add(t);
        templatesAdded++;
      } else if (isEmpty(templates[i]) && !isEmpty(t)) {
        templates[i] = t;
        templatesAdded++;
      }
    }
    plan._count(
      RestoreSection.templates,
      backupTemplates.length,
      templatesAdded,
    );
    plan._templates = templatesAdded == 0 ? null : templates;

    // Команды: по названию, значения — объединяются.
    final currentCommands = await storages.commands.load() ?? [];
    final backupCommands = contents.list(CommandsStore.defaultStorage.key);
    final merged = [
      for (final c in currentCommands) storages.commands.toJson(c),
    ];
    final commandsAdded = _mergeByName(merged, backupCommands, 'values');
    plan._count(RestoreSection.commands, backupCommands.length, commandsAdded);
    plan._commands = commandsAdded == 0
        ? null
        : _parseAll(merged, storages.commands.fromJson);

    // История действий: по id, новые сверху, не больше лимита.
    final history = await _merge(
      plan,
      RestoreSection.history,
      storages.history,
      contents.list(ActionLogStore.defaultStorage.key),
      (log) => log.id,
    );
    plan._history = history == null
        ? null
        : ([...history]..sort((a, b) => b.timestamp.compareTo(a.timestamp)))
              .take(ActionLogStore.maxEntries)
              .toList();

    // БАДы: категории и вещества — по id.
    plan._supplementCategories = await _merge(
      plan,
      RestoreSection.supplementCategories,
      storages.supplementCategories,
      contents.list(storages.supplementCategories.key),
      (c) => c.id,
    );
    plan._supplements = await _merge(
      plan,
      RestoreSection.supplements,
      storages.supplements,
      contents.list(storages.supplements.key),
      (s) => s.id,
    );

    plan._supplementSlang = await _merge(
      plan,
      RestoreSection.supplementSlang,
      storages.supplementSlang,
      contents.list(storages.supplementSlang.key),
      (e) => e.id,
    );

    // Рутины, их папки и комплексы, поток — по id.
    plan._routineFolders = await _merge(
      plan,
      RestoreSection.routineFolders,
      storages.routineFolders,
      contents.list(storages.routineFolders.key),
      (f) => f.id,
    );
    plan._routines = await _merge(
      plan,
      RestoreSection.routines,
      storages.routines,
      contents.list(storages.routines.key),
      (r) => r.id,
    );
    plan._routineComplexes = await _merge(
      plan,
      RestoreSection.routineComplexes,
      storages.routineComplexes,
      contents.list(storages.routineComplexes.key),
      (c) => c.id,
    );
    plan._exercises = await _merge(
      plan,
      RestoreSection.exercises,
      storages.exercises,
      contents.list(storages.exercises.key),
      (e) => e.id,
    );
    plan._inventory = await _merge(
      plan,
      RestoreSection.inventory,
      storages.inventory,
      contents.list(storages.inventory.key),
      (i) => i.id,
    );
    plan._flow = await _merge(
      plan,
      RestoreSection.flow,
      storages.flow,
      contents.list(storages.flow.key),
      (i) => i.id,
    );

    // Факты о днях: по id.
    final facts = FactsStore();
    await facts.load();
    final factIds = {for (final f in facts.facts) f.id};
    final backupFacts = [
      for (final row in contents.list('day_facts'))
        if (_tryParse(() => DayFact.fromJson(row)) case final fact?) fact,
    ];
    plan._facts = [
      for (final f in backupFacts)
        if (factIds.add(f.id)) f,
    ];
    plan._count(RestoreSection.facts, backupFacts.length, plan._facts.length);

    plan._settings = contents.settings;
    plan.inBackup[RestoreSection.settings] = plan._settings.length;
    plan.toAdd[RestoreSection.settings] = plan._settings.length;
    return plan;
  }

  void _count(RestoreSection section, int all, int added) {
    inBackup[section] = all;
    toAdd[section] = added;
  }

  /// Есть ли что добавить (без настроек).
  bool get hasData =>
      toAdd.entries.any((e) => e.key != RestoreSection.settings && e.value > 0);

  /// Записывает. [settings] — заменить и настройки; [only] — только эти
  /// категории (null — все). Возвращает, сколько добавлено по разделам.
  Future<Map<RestoreSection, int>> apply({
    required NotesController notes,
    required bool settings,
    Set<DataCategory>? only,
    RestoreStorages storages = const RestoreStorages(),
  }) async {
    bool chosen(RestoreSection s) =>
        only == null || only.contains(categoryOfSection(s));
    final done = <RestoreSection, int>{};
    done[RestoreSection.notes] = chosen(RestoreSection.notes)
        ? await notes.importNotes(_notes)
        : 0;
    Future<void> save<T>(
      RestoreSection section,
      List<T>? list,
      JsonListStore<T> storage,
    ) async {
      if (!chosen(section)) {
        done[section] = 0;
        return;
      }
      if (list != null) await storage.save(list);
      done[section] = toAdd[section] ?? 0;
    }

    await save(RestoreSection.trash, _trash, storages.trash);
    await save(RestoreSection.questFolders, _folders, storages.questFolders);
    await save(RestoreSection.quests, _quests, storages.quests);
    await save(RestoreSection.templates, _templates, storages.templates);
    await save(RestoreSection.commands, _commands, storages.commands);
    await save(RestoreSection.history, _history, storages.history);
    await save(
      RestoreSection.supplementCategories,
      _supplementCategories,
      storages.supplementCategories,
    );
    await save(RestoreSection.supplements, _supplements, storages.supplements);
    await save(
      RestoreSection.supplementSlang,
      _supplementSlang,
      storages.supplementSlang,
    );
    await save(
      RestoreSection.routineFolders,
      _routineFolders,
      storages.routineFolders,
    );
    await save(RestoreSection.routines, _routines, storages.routines);
    await save(
      RestoreSection.routineComplexes,
      _routineComplexes,
      storages.routineComplexes,
    );
    await save(RestoreSection.exercises, _exercises, storages.exercises);
    await save(RestoreSection.flow, _flow, storages.flow);
    await save(RestoreSection.inventory, _inventory, storages.inventory);
    if (chosen(RestoreSection.facts)) {
      if (_facts.isNotEmpty) {
        final facts = FactsStore();
        for (final f in _facts) {
          await facts.add(f);
        }
      }
      done[RestoreSection.facts] = _facts.length;
    } else {
      done[RestoreSection.facts] = 0;
    }
    if (settings) {
      done[RestoreSection.settings] = await _writeSettings(_settings);
    }
    return done;
  }

  static Future<int> _writeSettings(Map<String, Object?> values) async {
    final prefs = await SharedPreferences.getInstance();
    var written = 0;
    for (final MapEntry(:key, :value) in values.entries) {
      switch (value) {
        case bool v:
          await prefs.setBool(key, v);
        case int v:
          await prefs.setInt(key, v);
        case double v:
          await prefs.setDouble(key, v);
        case String v:
          await prefs.setString(key, v);
        case List v when v.every((e) => e is String):
          await prefs.setStringList(key, v.cast<String>());
        default:
          continue;
      }
      written++;
    }
    return written;
  }

  static List<T> _parseAll<T>(
    List<Map<String, dynamic>> rows,
    T Function(Map<String, dynamic>) fromJson,
  ) => [
    for (final row in rows)
      if (_tryParse(() => fromJson(row)) case final item?) item,
  ];

  /// Текущий список + новые из копии (по [identity]); null — добавлять нечего.
  static Future<List<T>?> _merge<T>(
    RestorePlan plan,
    RestoreSection section,
    JsonListStore<T> storage,
    List<Map<String, dynamic>> rows,
    String Function(T) identity,
  ) async {
    final current = await storage.load() ?? <T>[];
    final known = {for (final item in current) identity(item)};
    final backup = _parseAll(rows, storage.fromJson);
    final added = [
      for (final item in backup)
        if (known.add(identity(item))) item,
    ];
    plan._count(section, backup.length, added.length);
    return added.isEmpty ? null : [...current, ...added];
  }

  /// Объединяет списки `{name, <children>}` по имени на всех уровнях
  /// ([target] меняется). Возвращает, сколько элементов добавлено.
  static int _mergeByName(
    List<Map<String, dynamic>> target,
    List<Map<String, dynamic>> incoming,
    String childrenKey,
  ) {
    var added = 0;
    for (final item in incoming) {
      final name = item['name'];
      final i = target.indexWhere((t) => t['name'] == name);
      if (i < 0) {
        target.add(item);
        added++;
        continue;
      }
      final existing = Map<String, dynamic>.from(target[i]);
      final children = [
        for (final c in (existing[childrenKey] as List? ?? const []))
          if (c is Map) Map<String, dynamic>.from(c),
      ];
      final more = [
        for (final c in (item[childrenKey] as List? ?? const []))
          if (c is Map) Map<String, dynamic>.from(c),
      ];
      // У значений вложенные значения лежат в `children`.
      added += _mergeByName(children, more, 'children');
      existing[childrenKey] = children;
      target[i] = existing;
    }
    return added;
  }
}

/// Хранилища, куда пишется копия (тесты подменяют).
class RestoreStorages {
  const RestoreStorages();

  JsonListStore<DeletedNote> get trash => TrashStore.defaultStorage;
  JsonListStore<QuestFolder> get questFolders =>
      QuestsStore.defaultFolderStorage;
  JsonListStore<Quest> get quests => QuestsStore.defaultQuestStorage;
  JsonListStore<Template> get templates => TemplatesStore.defaultStorage;
  JsonListStore<Command> get commands => CommandsStore.defaultStorage;
  JsonListStore<ActionLog> get history => ActionLogStore.defaultStorage;
  JsonListStore<SupplementCategory> get supplementCategories =>
      SupplementsStore.defaultCategoryStorage;
  JsonListStore<Supplement> get supplements =>
      SupplementsStore.defaultSupplementStorage;
  JsonListStore<SlangEntry> get supplementSlang =>
      SupplementsStore.defaultSlangStorage;
  JsonListStore<RoutineFolder> get routineFolders =>
      RoutinesStore.defaultFolderStorage;
  JsonListStore<Routine> get routines => RoutinesStore.defaultRoutineStorage;
  JsonListStore<RoutineComplex> get routineComplexes =>
      RoutinesStore.defaultComplexStorage;
  JsonListStore<Exercise> get exercises => ExercisesStore.defaultStorage;
  JsonListStore<FlowItem> get flow => FlowStore.defaultStorage;
  JsonListStore<InventoryItem> get inventory => InventoryStore.defaultStorage;
}
