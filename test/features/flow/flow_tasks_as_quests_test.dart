// Задачи «Потока» — это квесты: быстрая задача кладёт квест в папку по
// умолчанию, отметка и название общие, старые задачи переносятся.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';

import '../../helpers/routine_stores.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<(QuestsStore, dynamic)> setup() async {
    final quests = QuestsStore();
    await quests.load();
    final flow = prefsFlowStore(quests: quests);
    await flow.load();
    return (quests, flow);
  }

  test(
    'быстрая задача: квест в папке по умолчанию со сроком на день',
    () async {
      final (quests, flow) = await setup();
      final task = flow.addTask(
        '2026-12-14',
        'Позвонить',
        folderName: 'Из потока',
      );
      expect(task.questId, isNotNull);
      final quest = quests.quests.single;
      expect(quest.title, 'Позвонить');
      expect(quest.folderId, QuestsStore.flowFolderId);
      expect(quests.folderById(QuestsStore.flowFolderId)!.name, 'Из потока');
      expect(quest.dueDate, DateTime(2026, 12, 14));
      expect(quest.number, isNotNull);
      // Папка одна, даже если задач много.
      flow.addTask('2026-12-14', 'Ещё', folderName: 'Из потока');
      expect(
        quests.folders.where((f) => f.id == QuestsStore.flowFolderId),
        hasLength(1),
      );
    },
  );

  test('отметка и название общие с квестом в обе стороны', () async {
    final (quests, flow) = await setup();
    final task = flow.addTask('2026-12-14', 'Позвонить');
    flow.toggle(task.id);
    expect(quests.quests.single.isCompleted, isTrue);
    expect(flow.isDone(flow.items.single), isTrue);

    // Сняли на вкладке «Квесты» — в «Потоке» тоже снято.
    quests.updateQuest(quests.quests.single.copyWith(isCompleted: false));
    expect(flow.isDone(flow.items.single), isFalse);

    flow.rename(task.id, 'Позвонить маме');
    expect(quests.quests.single.title, 'Позвонить маме');
    quests.updateQuest(quests.quests.single.copyWith(title: 'Маме'));
    expect(flow.titleOf(flow.items.single), 'Маме');
  });

  test('удаление: нетронутый квест уходит, с заметками остаётся', () async {
    final (quests, flow) = await setup();
    final a = flow.addTask('2026-12-14', 'Пустая');
    final b = flow.addTask('2026-12-14', 'С заметкой');
    quests.updateQuest(
      quests.quests
          .firstWhere((q) => q.title == 'С заметкой')
          .copyWith(notes: 'важно'),
    );
    flow.delete(a.id);
    flow.delete(b.id);
    expect(flow.items, isEmpty);
    expect(quests.quests.map((q) => q.title), ['С заметкой']);
  });

  test('старые задачи переносятся один раз; рутины не трогаются', () async {
    final quests = QuestsStore();
    await quests.load();
    final plain = prefsFlowStore();
    await plain.load();
    plain.addTask('2026-12-10', 'Старая');
    plain.addTask('2026-12-11', 'Сделанная');
    plain.toggle(plain.items.last.id);
    await plain.flush();

    final flow = prefsFlowStore(quests: quests);
    await flow.load();
    expect(flow.migrateTasks('Из потока'), 2);
    expect(flow.migrateTasks('Из потока'), 0);
    expect(quests.quests.map((q) => q.title), ['Старая', 'Сделанная']);
    final done = quests.quests.last;
    expect(done.isCompleted, isTrue);
    expect(done.dueDate, DateTime(2026, 12, 11));
    expect(flow.items.every((FlowItem i) => i.questId != null), isTrue);
  });

  test('в журнал пишет квест, а не пункт дня (без двойных записей)', () async {
    final history = ActionLogStore();
    await history.load();
    final quests = QuestsStore(history: history);
    await quests.load();
    final flow = prefsFlowStore(history: history, quests: quests);
    await flow.load();
    flow.addTask('2026-12-14', 'Позвонить');
    expect(history.logs.where((l) => l.action == 'create'), hasLength(1));
    expect(history.logs.single.metadata?['kind'], 'quest');
  });
}
