// test/features/history/activity_log_test.dart
import 'package:material_ui/material_ui.dart';
//
// Квесты, задачи и рутины пишут в журнал действий: создание, правка,
// выполнение и снятие отметки, удаление — в том же формате, что и заметки.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/history/models/action_log.dart';
import 'package:flutter_test_logger/features/history/ui/logs_page.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';

import '../../helpers/localized_app.dart';
import '../../helpers/routine_stores.dart';

ActionLogStore _history() => ActionLogStore(
  storage: JsonListStore<ActionLog>(
    key: 'test_action_logs',
    fromJson: ActionLog.fromJson,
    toJson: (l) => l.toJson(),
  ),
);

/// Журнал от старых записей к новым: «действие вид название».
List<String> _lines(ActionLogStore history) => [
  for (final l in history.logs.reversed)
    '${l.action} ${l.metadata?['kind']} ${l.noteText}',
];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('квест: создание, правка, выполнение, снятие, удаление', () async {
    final history = _history();
    final store = QuestsStore(history: history);
    await store.load();
    store.addQuest(
      Quest(
        id: 'q',
        title: 'Ремонт',
        folderId: Quest.rootFolderId,
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    final quest = store.quests.single;
    store.updateQuest(quest.copyWith(title: 'Ремонт кухни'));
    store.updateQuest(store.quests.single.copyWith(isCompleted: true));
    store.updateQuest(store.quests.single.copyWith(isCompleted: false));
    store.deleteQuest('q');
    await store.flush();

    expect(_lines(history), [
      'create quest Ремонт',
      'edit quest Ремонт кухни',
      'complete quest Ремонт кухни',
      'uncomplete quest Ремонт кухни',
      'delete quest Ремонт кухни',
    ]);
    expect(history.logs.last.metadata?['code'], quest.code);
  });

  test('задача и рутина в «Потоке», рутина в библиотеке', () async {
    final history = _history();
    final flow = prefsFlowStore(history: history);
    final routines = prefsRoutinesStore(history: history);
    await flow.load();
    await routines.load();

    routines.addRoutine('Зарядка', ['Отжимания']);
    final routine = routines.routines.single;
    routines.updateRoutine(routine.copyWith(title: 'Утренняя зарядка'));
    flow.addRoutine('2026-12-13', routines.routines.single);
    flow.addTask('2026-12-13', 'Купить хлеб');
    final day = flow.itemsOn('2026-12-13');
    flow.toggle(day[0].id);
    flow.toggle(day[1].id);
    flow.toggle(day[1].id);
    flow.rename(day[1].id, 'Купить батон');
    // Сворачивание шагов — не действие для журнала.
    flow.setCollapsed(day[0].id, true);
    flow.delete(day[1].id);
    routines.deleteRoutine(routine.id);
    await flow.flush();
    await routines.flush();

    expect(_lines(history), [
      'create routine Зарядка',
      'edit routine Утренняя зарядка',
      'create task Купить хлеб',
      'complete routine Утренняя зарядка',
      'complete task Купить хлеб',
      'uncomplete task Купить хлеб',
      'edit task Купить батон',
      'delete task Купить батон',
      'delete routine Утренняя зарядка',
    ]);
  });

  testWidgets('журнал показывает, что именно изменилось', (tester) async {
    await tester.pumpWidget(
      localizedApp(
        LogsPage(
          actionLogs: [
            ActionLog(
              id: '1',
              action: 'complete',
              noteText: 'Ремонт',
              timestamp: DateTime(2026, 12, 13, 10),
              metadata: {'kind': 'quest', 'id': 'q'},
            ),
            ActionLog(
              id: '2',
              action: 'create',
              noteText: 'Заметка',
              timestamp: DateTime(2026, 12, 13, 9),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Completed · Quest'), findsOneWidget);
    // «Created» есть и в фильтре-чипе, и в заголовке записи.
    expect(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Created'),
      ),
      findsOneWidget,
    );
  });
}
