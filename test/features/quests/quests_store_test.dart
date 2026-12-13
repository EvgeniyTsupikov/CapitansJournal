// test/features/quests/quests_store_test.dart

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';

Quest _quest(String id, String folderId) => Quest(
  id: id,
  title: id,
  folderId: folderId,
  createdAt: DateTime(2025, 1, 1),
);

/// Хранилища, открытые в текущем тесте.
final _opened = <QuestsStore>[];

/// Новое хранилище, прочитанное заново, — после того как все прежние
/// дописали свои изменения.
Future<QuestsStore> _reloaded() async {
  for (final previous in _opened) {
    await previous.flush();
  }
  final store = QuestsStore();
  _opened.add(store);
  await store.load();
  return store;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _opened.clear();
  });

  test('первый запуск создаёт папки-примеры и сохраняет их', () async {
    final store = await _reloaded();
    expect(store.folders.map((f) => f.name), QuestsStore.defaultFolderNames);
    expect(store.quests, isEmpty);

    final again = await _reloaded();
    expect(again.folders.map((f) => f.id), store.folders.map((f) => f.id));
  });

  test('папку можно добавить, переименовать и переместить', () async {
    final store = await _reloaded();
    store.addFolder('Новая');
    final id = store.folders.last.id;
    store.renameFolder(id, 'Другая');
    store.moveFolder(store.folders.length - 1, 0);

    final saved = await _reloaded();
    expect(saved.folders.first.name, 'Другая');
    expect(saved.folders.first.updatedAt, isNotNull);
    expect(saved.folders.length, QuestsStore.defaultFolderNames.length + 1);
  });

  test('счётчики папки учитывают вложенные папки', () async {
    final store = await _reloaded();
    store.addFolder('Дом');
    final home = store.folders.last.id;
    store.addFolder('Ремонт', parentId: home);
    final repair = store.folders.last.id;
    store.addFolder('Краска', parentId: repair);
    final paint = store.folders.last.id;
    store.addQuest(_quest('q1', paint));
    store.addQuest(_quest('q2', repair).copyWith(isCompleted: true));
    store.addQuest(_quest('q3', home));

    expect(store.questCount(paint), 1);
    expect(store.questCount(repair), 2);
    expect(store.questCount(home), 3);
    expect(store.completedCount(home), 1);
    expect(store.completedCount(paint), 0);
  });

  test('удаление папки удаляет её квесты', () async {
    final store = await _reloaded();
    final a = store.folders[0].id;
    final b = store.folders[1].id;
    store.replaceQuestsIn(a, [_quest('q1', a), _quest('q2', a)]);
    store.replaceQuestsIn(b, [_quest('q3', b)]);
    expect(store.questCount(a), 2);

    store.deleteFolder(a);

    final saved = await _reloaded();
    expect(saved.folders.any((f) => f.id == a), isFalse);
    expect(saved.quests.map((q) => q.id), ['q3']);
  });

  test('replaceQuestsIn меняет только квесты своей папки', () async {
    final store = await _reloaded();
    final a = store.folders[0].id;
    final b = store.folders[1].id;
    store.replaceQuestsIn(a, [_quest('q1', a)]);
    store.replaceQuestsIn(b, [_quest('q2', b)]);
    store.replaceQuestsIn(a, [_quest('q3', a), _quest('q4', a)]);

    final saved = await _reloaded();
    expect(saved.questsIn(a).map((q) => q.id), ['q3', 'q4']);
    expect(saved.questsIn(b).map((q) => q.id), ['q2']);
  });

  test('вложенные папки: список, путь, порядок по дереву', () async {
    final store = await _reloaded();
    final home = store.folders[0].id;
    store.addFolder('Repairs', parentId: home);
    final repairs = store.folders.last.id;
    store.addFolder('Paint', parentId: repairs);
    final paint = store.folders.last.id;

    expect(
      store.foldersIn(null).map((f) => f.name),
      QuestsStore.defaultFolderNames,
    );
    expect(store.foldersIn(home).map((f) => f.id), [repairs]);
    expect(
      store.folderPath(paint),
      '${QuestsStore.defaultFolderNames.first} / Repairs / Paint',
    );
    expect(store.foldersByTree.take(3).map((f) => f.id), [
      home,
      repairs,
      paint,
    ]);

    final saved = await _reloaded();
    expect(saved.foldersIn(repairs).single.name, 'Paint');
  });

  test('папка, чей родитель пропал, видна на первом экране', () async {
    final store = await _reloaded();
    store.addFolder('Orphan', parentId: 'gone');
    expect(store.foldersIn(null).last.name, 'Orphan');
    expect(store.folderPath(store.folders.last.id), 'Orphan');
  });

  test('удаление папки удаляет вложенные папки и их квесты', () async {
    final store = await _reloaded();
    final home = store.folders[0].id;
    final other = store.folders[1].id;
    store.addFolder('Repairs', parentId: home);
    final repairs = store.folders.last.id;
    store.addFolder('Paint', parentId: repairs);
    final paint = store.folders.last.id;
    store.addQuest(_quest('q1', paint));
    store.addQuest(_quest('q2', other));
    store.addQuest(_quest('q3', Quest.rootFolderId));

    store.deleteFolder(home);

    final saved = await _reloaded();
    expect(saved.folders.map((f) => f.id), isNot(contains(repairs)));
    expect(saved.folders.map((f) => f.id), isNot(contains(paint)));
    expect(saved.quests.map((q) => q.id), ['q2', 'q3']);
  });

  test('moveFolderIn меняет порядок только среди соседей', () async {
    final store = await _reloaded();
    final home = store.folders[0].id;
    store.addFolder('A', parentId: home);
    store.addFolder('B', parentId: home);
    final before = store.foldersIn(null).map((f) => f.id).toList();

    store.moveFolderIn(home, 1, 0);

    final saved = await _reloaded();
    expect(saved.foldersIn(home).map((f) => f.name), ['B', 'A']);
    expect(saved.foldersIn(null).map((f) => f.id), before);
  });

  test('квесты: добавить, изменить, удалить; теги по частоте', () async {
    final store = await _reloaded();
    store.addQuest(
      _quest('q1', Quest.rootFolderId).copyWith(tags: ['health', 'finance']),
    );
    store.addQuest(_quest('q2', Quest.rootFolderId).copyWith(tags: ['health']));
    store.addQuest(_quest('q3', Quest.rootFolderId).copyWith(tags: ['growth']));
    expect(store.allTags, ['health', 'finance', 'growth']);

    store.updateQuest(store.quests.first.copyWith(title: 'Run'));
    store.deleteQuest('q3');

    final saved = await _reloaded();
    expect(saved.questsIn(Quest.rootFolderId).map((q) => q.title), [
      'Run',
      'q2',
    ]);
    expect(saved.quests.first.tags, ['health', 'finance']);
  });

  test('номера квестов: по порядку, не повторяются после удаления', () async {
    final store = await _reloaded();
    store.addQuest(_quest('q1', Quest.rootFolderId));
    store.addQuest(_quest('q2', Quest.rootFolderId));
    expect(store.quests.map((q) => q.code), ['Q-1', 'Q-2']);

    store.deleteQuest('q2');
    store.addQuest(_quest('q3', Quest.rootFolderId));
    expect(store.quests.last.number, 3);

    // Правка без номера номер не теряет.
    store.updateQuest(_quest('q1', Quest.rootFolderId).copyWith(title: 'X'));
    expect(store.byNumber(1)?.title, 'X');

    final saved = await _reloaded();
    expect(saved.quests.map((q) => q.number), [1, 3]);
    saved.addQuest(_quest('q4', Quest.rootFolderId));
    expect(saved.quests.last.number, 4);
  });

  test(
    'старые квесты получают номера по дате создания, повторы — новые',
    () async {
      SharedPreferences.setMockInitialValues({
        'quests_json': jsonEncode([
          _quest('late', 'f').copyWith(createdAt: DateTime(2025, 3)).toJson(),
          _quest('early', 'f').copyWith(createdAt: DateTime(2025, 1)).toJson(),
          _quest('a', 'f').copyWith(number: 7).toJson(),
          _quest('b', 'f').copyWith(number: 7).toJson(),
        ]),
      });
      final store = await _reloaded();
      final byId = {for (final q in store.quests) q.id: q.number};
      expect(byId['a'], 7);
      expect(byId['early'], 8);
      expect(byId['b'], 9);
      expect(byId['late'], 10);
      expect(store.quests.map((q) => q.number).toSet(), hasLength(4));
    },
  );
}
