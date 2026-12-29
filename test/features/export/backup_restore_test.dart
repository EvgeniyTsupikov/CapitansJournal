// test/features/export/backup_restore_test.dart
//
// Восстановление из полной копии: добавляется только то, чего нет; уже
// перенесённое вручную не задваивается; папки квестов совпадают по имени,
// команды объединяются по названиям; старые копии (notes_json) читаются;
// настройки — только по выбору; только выбранные категории; копия
// с выбранными категориями; повтор ничего не добавляет.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/commands/data/commands_store.dart';
import 'package:flutter_test_logger/features/export/data/backup_data.dart';
import 'package:flutter_test_logger/features/export/data/backup_restore.dart';
import 'package:flutter_test_logger/features/export/data/data_category.dart';
import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/import/data/zip_import.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/features/templates/data/templates_store.dart';
import 'package:flutter_test_logger/features/templates/models/template.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';

import '../../helpers/in_memory_notes.dart';

String _list(List<Map<String, Object?>> items) => jsonEncode(items);

Map<String, Object?> _fact(String id, String day) => {
  'id': id,
  'day': day,
  'kind': 'location',
  'value': {'text': 'Мюнхен'},
  'source': 'user',
  'source_detail': null,
  'confidence': null,
  'evidence': const [],
  'status': 'confirmed',
  'created_at_utc': DateTime.utc(2025, 3, 14).millisecondsSinceEpoch,
  'decided_at_utc': null,
  'supersedes': null,
};

/// Копия «со старого телефона».
BackupContents _backup() => BackupContents(
  exportedAt: DateTime(2026, 12, 1),
  data: {
    'isDarkTheme': false,
    'languageCode': 'de',
    'tab_order': ['notes', 'calendar'],
    'last_tab': 'calendar',
    'notes_json': '[]',
    'active_notes': [
      Note(
        text: 'Перенесён руками',
        createdAt: DateTime(2025, 3, 14, 8),
      ).toJson(),
      Note(
        text: 'Только в копии',
        createdAt: DateTime(2025, 3, 14, 9),
      ).toJson(),
    ],
    'deleted_notes_json': _list([
      {
        'note': Note(
          text: 'Удалённая',
          createdAt: DateTime(2025, 3, 1, 7),
        ).toJson(),
        'deletedAt': DateTime(2026, 12, 1, 12).toIso8601String(),
      },
    ]),
    'quest_folders_json': _list([
      QuestFolder(
        id: 'old-work',
        name: 'Бытовуха',
        createdAt: DateTime(2025),
      ).toJson(),
      QuestFolder(
        id: 'old-trip',
        name: 'Поездки',
        createdAt: DateTime(2025),
      ).toJson(),
    ]),
    'quests_json': _list([
      Quest(
        id: 'q1',
        title: 'Виза',
        folderId: 'old-work',
        createdAt: DateTime(2025),
      ).toJson(),
      Quest(
        id: 'q2',
        title: 'Билеты',
        folderId: 'old-trip',
        createdAt: DateTime(2025),
      ).toJson(),
    ]),
    'templates_json': _list([
      Template(
        id: '1',
        name: 'Утро',
        location: 'Дом',
        state: 'бодр',
        practices: 'зарядка',
      ).toJson(),
      Template(
        id: '3',
        name: 'Обед',
        location: '',
        state: '',
        practices: 'прогулка',
      ).toJson(),
    ]),
    'commands_json': _list([
      {
        'name': 'location',
        'values': [
          {
            'name': 'Germany',
            'children': [
              {'name': 'Berlin', 'children': <Object>[]},
            ],
          },
          {'name': 'Poland', 'children': <Object>[]},
        ],
      },
    ]),
    'action_logs_json': _list([
      {
        'id': 'log-old',
        'action': 'create',
        'noteText': 'Только в копии',
        'timestamp': DateTime(2025, 3, 14, 9).toIso8601String(),
        'metadata': null,
      },
    ]),
    'day_facts': [_fact('fact-old', '2025-03-14')],
  },
);

void main() {
  useInMemoryNotes();

  late NotesController notes;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'isDarkTheme': true,
      'languageCode': 'ru',
    });
    notes = NotesController(history: ActionLogStore(), trash: TrashStore());
    await notes.load();
    // Новый телефон: одна запись уже перенесена руками, папки и команды
    // по умолчанию, пустые шаблоны.
    await notes.importNotes([
      Note(text: 'Перенесён руками', createdAt: DateTime(2025, 3, 14, 8)),
    ]);
    final quests = QuestsStore();
    await quests.load();
    // Папки по умолчанию записываются в фоне — ждём записи.
    await quests.flush();
    await TemplatesStore().load();
    await CommandsStore().load();
  });

  test('adds only what is missing and maps folders by name', () async {
    final plan = await RestorePlan.build(_backup(), currentNotes: notes.notes);
    expect(plan.toAdd[RestoreSection.notes], 1);
    expect(plan.inBackup[RestoreSection.notes], 2);
    expect(plan.toAdd[RestoreSection.trash], 1);
    // «Бытовуха» уже есть (папка по умолчанию), «Поездки» — новая.
    expect(plan.toAdd[RestoreSection.questFolders], 1);
    expect(plan.toAdd[RestoreSection.quests], 2);
    // Пустой «Утро» заполняется, «Обед» добавляется.
    expect(plan.toAdd[RestoreSection.templates], 2);
    // Berlin и Poland (Germany уже есть по умолчанию — объединяется).
    expect(plan.toAdd[RestoreSection.commands], 2);
    expect(plan.toAdd[RestoreSection.history], 1);
    expect(plan.toAdd[RestoreSection.facts], 1);

    await plan.apply(notes: notes, settings: false);

    expect(notes.notes.map((n) => n.text).toSet(), {
      'Перенесён руками',
      'Только в копии',
    });
    final trash = TrashStore();
    await trash.load();
    expect(trash.items.map((d) => d.note.text), ['Удалённая']);

    final quests = QuestsStore();
    await quests.load();
    final work = quests.folders.firstWhere((f) => f.name == 'Бытовуха');
    expect(work.id, isNot('old-work'));
    expect(quests.folders.where((f) => f.name == 'Бытовуха'), hasLength(1));
    expect(quests.folders.map((f) => f.name), contains('Поездки'));
    expect(quests.quests.firstWhere((q) => q.id == 'q1').folderId, work.id);
    expect(quests.quests.firstWhere((q) => q.id == 'q2').folderId, 'old-trip');

    final templates = TemplatesStore();
    await templates.load();
    expect(
      templates.templates.firstWhere((t) => t.id == '1').practices,
      'зарядка',
    );
    expect(templates.templates.map((t) => t.id), containsAll(['1', '2', '3']));

    final commands = CommandsStore();
    await commands.load();
    final location = commands.commands.firstWhere((c) => c.name == 'location');
    final germany = location.values.firstWhere((v) => v.name == 'Germany');
    expect(
      germany.children.map((c) => c.name),
      containsAll(['Munich', 'Berlin']),
    );
    expect(location.values.map((v) => v.name), contains('Poland'));

    final facts = FactsStore();
    await facts.load();
    expect(facts.facts.map((f) => f.id), ['fact-old']);

    // Настройки не тронуты.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('isDarkTheme'), isTrue);
    expect(prefs.getString('languageCode'), 'ru');

    // Повтор ничего не добавляет.
    final again = await RestorePlan.build(_backup(), currentNotes: notes.notes);
    expect(
      again.toAdd.entries
          .where((e) => e.key != RestoreSection.settings && e.value > 0)
          .map((e) => e.key),
      isEmpty,
    );
    expect(again.hasData, isFalse);
  });

  test('settings are restored only when asked, without screen state', () async {
    final plan = await RestorePlan.build(_backup(), currentNotes: notes.notes);
    await plan.apply(notes: notes, settings: true);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('isDarkTheme'), isFalse);
    expect(prefs.getString('languageCode'), 'de');
    expect(prefs.getStringList('tab_order'), ['notes', 'calendar']);
    expect(prefs.getString('last_tab'), isNull);
  });

  test('only the chosen categories are restored', () async {
    final plan = await RestorePlan.build(_backup(), currentNotes: notes.notes);
    final done = await plan.apply(
      notes: notes,
      settings: false,
      only: {DataCategory.quests},
    );
    expect(done[RestoreSection.quests], 2);
    expect(done[RestoreSection.questFolders], 1);
    expect(done[RestoreSection.notes], 0);
    expect(done[RestoreSection.templates], 0);
    expect(notes.notes.map((n) => n.text), ['Перенесён руками']);
    final trash = TrashStore();
    await trash.load();
    expect(trash.items, isEmpty);
    final quests = QuestsStore();
    await quests.load();
    expect(quests.folders.map((f) => f.name), contains('Поездки'));

    final again = await RestorePlan.build(_backup(), currentNotes: notes.notes);
    expect(again.toAdd[RestoreSection.quests], 0);
    expect(again.toAdd[RestoreSection.notes], 1);
  });

  test('a backup keeps only the chosen categories', () {
    final backup = <String, Object?>{
      'active_notes': [],
      'deleted_notes_json': '[]',
      'quests_json': '[]',
      'quest_folders_json': '[]',
      'supplements_json': '[]',
      'system_log_json': '[]',
      'unknown_list_json': '[]',
      'isDarkTheme': true,
    };
    expect(
      filterBackup(backup, {DataCategory.quests, DataCategory.settings}).keys,
      ['quests_json', 'quest_folders_json', 'isDarkTheme'],
    );
    expect(filterBackup(backup, {DataCategory.notes}).keys, ['active_notes']);
    // Неизвестные списки — только в копии «всего».
    expect(filterBackup(backup, DataCategory.values.toSet()).keys, backup.keys);
  });

  test('nested quest folders map by name inside the same parent', () async {
    final current = QuestsStore();
    await current.load();
    final home = current.folders.firstWhere((f) => f.name == 'Бытовуха');
    // Здесь уже есть «Бытовуха / Ремонт»; в копии ещё «Ремонт / Краска»
    // и «Ремонт» верхнего уровня — это другая папка.
    current.addFolder('Ремонт', parentId: home.id);
    final repairs = current.folders.last;
    await current.flush();

    final backup = BackupContents(
      data: {
        'quest_folders_json': _list([
          // Ребёнок раньше родителя — порядок в копии не важен.
          QuestFolder(
            id: 'b-paint',
            name: 'Краска',
            parentId: 'b-repairs',
            createdAt: DateTime(2025),
          ).toJson(),
          QuestFolder(
            id: 'b-repairs',
            name: 'Ремонт',
            parentId: 'b-home',
            createdAt: DateTime(2025),
          ).toJson(),
          QuestFolder(id: 'b-home', name: 'Бытовуха', createdAt: DateTime(2025))
              .toJson(),
          QuestFolder(id: 'b-top', name: 'Ремонт', createdAt: DateTime(2025))
              .toJson(),
        ]),
        'quests_json': _list([
          Quest(
            id: 'q-paint',
            title: 'Купить краску',
            folderId: 'b-paint',
            tags: ['финансы'],
            createdAt: DateTime(2025),
          ).toJson(),
          Quest(
            id: 'q-root',
            title: 'Без папки',
            folderId: Quest.rootFolderId,
            createdAt: DateTime(2025),
          ).toJson(),
        ]),
      },
    );
    final plan = await RestorePlan.build(backup, currentNotes: notes.notes);
    expect(plan.toAdd[RestoreSection.questFolders], 2);
    await plan.apply(notes: notes, settings: false);

    final quests = QuestsStore();
    await quests.load();
    final paint = quests.folders.singleWhere((f) => f.name == 'Краска');
    expect(paint.parentId, repairs.id);
    final top = quests.folders.singleWhere((f) => f.id == 'b-top');
    expect(top.parentId, isNull);
    expect(quests.quests.firstWhere((q) => q.id == 'q-paint').folderId,
        paint.id);
    expect(quests.quests.firstWhere((q) => q.id == 'q-paint').tags,
        ['финансы']);
    expect(quests.questsIn(Quest.rootFolderId).map((q) => q.id), ['q-root']);
  });

  test('routines, complexes and the flow are restored by id', () async {
    final created = DateTime(2026, 12, 1);
    final backup = BackupContents(
      data: {
        'routine_folders_json': _list([
          RoutineFolder(id: 'rf', name: 'Спорт', createdAt: created).toJson(),
        ]),
        'routines_json': _list([
          Routine(
            id: 'r1',
            title: 'Отжимания',
            steps: ['20'],
            folderId: 'rf',
            createdAt: created,
          ).toJson(),
        ]),
        'routine_complexes_json': _list([
          RoutineComplex(
            id: 'c1',
            name: 'Утро',
            routineIds: ['r1'],
            createdAt: created,
          ).toJson(),
        ]),
        'flow_items_json': _list([
          FlowItem(
            id: 'i1',
            day: '2026-12-01',
            title: 'Отжимания',
            routineId: 'r1',
            done: true,
            createdAt: created,
          ).toJson(),
        ]),
      },
    );
    expect(
      filterBackup(backup.data, {DataCategory.routines}).keys,
      hasLength(4),
    );
    final plan = await RestorePlan.build(backup, currentNotes: notes.notes);
    expect(plan.toAdd[RestoreSection.routineFolders], 1);
    expect(plan.toAdd[RestoreSection.routines], 1);
    expect(plan.toAdd[RestoreSection.routineComplexes], 1);
    expect(plan.toAdd[RestoreSection.flow], 1);
    await plan.apply(notes: notes, settings: false);

    final routines = RoutinesStore();
    await routines.load();
    expect(routines.routinesIn('rf').single.steps, ['20']);
    expect(routines.routinesOf(routines.complexes.single).single.id, 'r1');
    final flow = FlowStore();
    await flow.load();
    expect(flow.itemsOn('2026-12-01').single.done, isTrue);

    final again = await RestorePlan.build(backup, currentNotes: notes.notes);
    expect(again.toAdd[RestoreSection.flow], 0);
  });

  test('a new category is chosen even if export categories were saved before',
      () async {
    SharedPreferences.setMockInitialValues({
      exportCategoriesKey: ['notes', 'quests'],
    });
    expect(await loadExportCategories(), {
      DataCategory.notes,
      DataCategory.quests,
      DataCategory.routines,
      DataCategory.inventory,
    });
    await saveExportCategories({DataCategory.notes});
    expect(await loadExportCategories(), {DataCategory.notes});
  });

  test('old backups keep notes in notes_json', () async {
    final old = BackupContents(
      data: {
        'notes_json': jsonEncode([
          Note(
            text: 'Из версии 1.3',
            createdAt: DateTime(2024, 5, 1, 10),
          ).toJson(),
        ]),
      },
    );
    final plan = await RestorePlan.build(old, currentNotes: notes.notes);
    expect(plan.toAdd[RestoreSection.notes], 1);
    await plan.apply(notes: notes, settings: false);
    expect(notes.notes.map((n) => n.text), contains('Из версии 1.3'));
  });

  test('round trip: export ZIP backup restores into an empty app', () async {
    final bytes = MarkdownExport.buildZip(
      notes: notes.notes,
      backup: await collectBackup(notes.notes),
      exportedAt: DateTime(2026, 12, 5, 10),
    );
    final result = parseZipImport(bytes);
    final backup = result.backup!;
    expect(backup.exportedAt, isNotNull);
    expect(backup.notes.map((n) => n.text), ['Перенесён руками']);
  });

  test('damaged backup file is reported', () {
    expect(
      () => BackupContents.fromJsonText('{"data": 5}'),
      throwsFormatException,
    );
  });
}
