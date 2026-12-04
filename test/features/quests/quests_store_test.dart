// test/features/quests/quests_store_test.dart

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

Future<QuestsStore> _reloaded() async {
  final store = QuestsStore();
  await store.load();
  return store;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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
}
