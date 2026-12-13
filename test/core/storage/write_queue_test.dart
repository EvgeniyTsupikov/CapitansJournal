// test/core/storage/write_queue_test.dart
//
// Очередь записей: строго по порядку, ошибка не останавливает очередь,
// idle ждёт всё поставленное; работает и внутри runAsync виджет-теста.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/write_queue.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';

void main() {
  test('по порядку, даже если ранняя запись дольше', () async {
    final queue = WriteQueue();
    final log = <String>[];
    final slow = Completer<void>();
    queue.add(() async {
      await slow.future;
      log.add('first');
    });
    queue.add(() async => log.add('second'));
    await Future<void>.delayed(Duration.zero);
    expect(log, isEmpty);
    slow.complete();
    await queue.idle;
    expect(log, ['first', 'second']);
  });

  test('ошибка записи не останавливает следующие', () async {
    final queue = WriteQueue();
    final log = <String>[];
    queue.add(() async => throw StateError('disk'));
    queue.add(() async => log.add('after'));
    await queue.idle;
    expect(log, ['after']);
  });

  test('пустая очередь сразу готова', () async {
    await WriteQueue().idle;
  });

  testWidgets('хранилище, созданное в тесте, дожидается записи в runAsync',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = QuestsStore();
    await tester.runAsync(() async {
      await store.load();
      store.addQuest(Quest(
        id: 'x',
        title: 'x',
        folderId: Quest.rootFolderId,
        createdAt: DateTime(2026),
      ));
      await store.flush().timeout(const Duration(seconds: 5));
      final again = QuestsStore();
      await again.load();
      expect(again.quests.single.id, 'x');
    });
  });
}
