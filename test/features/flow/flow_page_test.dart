// test/features/flow/flow_page_test.dart
//
// Рутины и «Поток» на экране: создать рутины (в папке и без), собрать
// комплекс, добавить комплекс и задачу в поток, отметить, перейти на
// другой день.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';
import 'package:flutter_test_logger/features/flow/ui/flow_page.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/features/routines/ui/routine_library_page.dart';

import '../../helpers/localized_app.dart';
import '../../helpers/routine_stores.dart';

Future<void> _tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

/// «+» в библиотеке → «Новая рутина»: название и шаги.
Future<void> _newRoutine(
  WidgetTester tester,
  String title,
  String steps,
) async {
  await _tapKey(tester, 'routine_add');
  await _tapKey(tester, 'routine_new_routine');
  await tester.enterText(find.byKey(const Key('routine_name')), title);
  await tester.enterText(find.byKey(const Key('routine_steps')), steps);
  await tester.pump();
  await _tapKey(tester, 'routine_save');
}

void main() {
  late RoutinesStore routines;
  late FlowStore flow;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    routines = prefsRoutinesStore();
    flow = prefsFlowStore();
  });

  testWidgets('библиотека: рутины без папки и в папке, комплекс',
      (tester) async {
    await tester.pumpWidget(
      localizedApp(RoutineLibraryPage(store: routines)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('routines_empty')), findsOneWidget);

    await _newRoutine(tester, 'Brush teeth', '');
    expect(find.byKey(const Key('routine_Brush teeth')), findsOneWidget);

    // Папка и рутина в ней.
    await _tapKey(tester, 'routine_add');
    await _tapKey(tester, 'routine_new_folder');
    await tester.enterText(find.byKey(const Key('ask_text_field')), 'Sport');
    await tester.pump();
    await _tapKey(tester, 'ask_text_save');
    await tester.tap(find.text('Sport'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Sport'), findsOneWidget);
    await _newRoutine(tester, 'Exercises', 'Push-ups\nSquats');
    expect(find.text('Push-ups, Squats'), findsOneWidget);
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    expect(find.text('1 routine'), findsOneWidget);

    // Комплекс из двух рутин.
    await _tapKey(tester, 'routine_complexes');
    expect(find.text('No complexes yet. Build one from routines, e.g. “Morning routine”.'),
        findsOneWidget);
    await _tapKey(tester, 'complex_add');
    await tester.enterText(find.byKey(const Key('complex_name')), 'Morning');
    await _tapKey(tester, 'complex_add_routines');
    await _tapKey(tester, 'pick_routine_Exercises');
    await _tapKey(tester, 'pick_routine_Brush teeth');
    await _tapKey(tester, 'pick_routines_ok');
    await _tapKey(tester, 'complex_save');
    expect(find.text('Morning'), findsOneWidget);
    // Порядок — как в библиотеке: сначала без папки, потом папки.
    expect(find.text('Brush teeth → Exercises'), findsOneWidget);

    final saved = prefsRoutinesStore();
    await tester.runAsync(saved.load);
    expect(saved.routinesIn(Routine.rootFolderId).single.title, 'Brush teeth');
    expect(saved.complexes.single.name, 'Morning');
  });

  testWidgets('поток: комплекс, задача, галочки, другой день', (tester) async {
    routines.addRoutine('Exercises', ['Push-ups', 'Squats']);
    routines.addRoutine('Surya namaskar', []);
    routines.addComplex('Morning', [
      for (final r in routines.routines) r.id,
    ]);
    await tester.pumpWidget(localizedApp(FlowPage(
      flow: flow,
      routines: routines,
      now: () => DateTime(2026, 12, 6, 9),
    )));
    await tester.pumpAndSettle();
    expect(find.text('Sunday, December 6'), findsOneWidget);
    expect(find.byKey(const Key('flow_empty')), findsOneWidget);

    await _tapKey(tester, 'flow_add');
    await _tapKey(tester, 'flow_add_complex');
    await _tapKey(tester, 'pick_complex_Morning');
    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('Exercises'), findsOneWidget);
    expect(find.text('• Push-ups'), findsOneWidget);
    expect(find.text('• Squats'), findsOneWidget);
    expect(find.text('Done 0 of 2'), findsOneWidget);

    // Нажатие на рутину сворачивает шаги (галочку не ставит), ещё одно —
    // разворачивает.
    await _tapKey(tester, 'flow_item_0');
    expect(find.text('• Push-ups'), findsNothing);
    expect(find.text('2 steps'), findsOneWidget);
    expect(find.text('Done 0 of 2'), findsOneWidget);
    // Свёрнутое остаётся свёрнутым после смены дня.
    await _tapKey(tester, 'flow_next');
    await _tapKey(tester, 'flow_today');
    expect(find.text('• Push-ups'), findsNothing);
    await _tapKey(tester, 'flow_item_0');
    expect(find.text('• Push-ups'), findsOneWidget);
    // Нажатие на сам список шагов тоже сворачивает.
    expect(find.byKey(const Key('flow_steps_0')), findsOneWidget);
    await tester.tap(find.text('• Push-ups'));
    await tester.pumpAndSettle();
    expect(find.text('• Squats'), findsNothing);
    await _tapKey(tester, 'flow_item_0');

    await _tapKey(tester, 'flow_add');
    await _tapKey(tester, 'flow_add_task');
    await tester.enterText(find.byKey(const Key('ask_text_field')), 'Steam feet');
    await tester.pump();
    await _tapKey(tester, 'ask_text_save');
    expect(find.text('Steam feet'), findsOneWidget);

    await _tapKey(tester, 'flow_check_0');
    await _tapKey(tester, 'flow_check_2');
    expect(find.text('Done 2 of 3'), findsOneWidget);
    expect(flow.itemsOn('2026-12-06').first.done, isTrue);

    // Следующий день — пусто, «Сегодня» возвращает.
    await _tapKey(tester, 'flow_next');
    expect(find.text('Monday, December 7'), findsOneWidget);
    expect(find.byKey(const Key('flow_empty')), findsOneWidget);
    await _tapKey(tester, 'flow_today');
    expect(find.text('Done 2 of 3'), findsOneWidget);

    // Удаление пункта.
    await _tapKey(tester, 'flow_menu_2');
    await _tapKey(tester, 'flow_delete');
    expect(find.text('Steam feet'), findsNothing);
    expect(find.text('Done 1 of 2'), findsOneWidget);
  });

  testWidgets('без рутин — подсказка вместо выбора', (tester) async {
    await tester.pumpWidget(localizedApp(FlowPage(
      flow: flow,
      routines: routines,
    )));
    await tester.pumpAndSettle();
    await _tapKey(tester, 'flow_add');
    await _tapKey(tester, 'flow_add_routine');
    expect(
      find.text('No routines yet. Create them in “Routines” (button at the top).'),
      findsOneWidget,
    );
  });

  testWidgets('«шапки» соседних дней: нажатие и протяжка за край',
      (tester) async {
    await tester.pumpWidget(localizedApp(FlowPage(
      flow: flow,
      routines: routines,
      now: () => DateTime(2026, 12, 6, 9),
    )));
    await tester.pumpAndSettle();
    final date = find.byKey(const Key('flow_date'));
    expect(find.descendant(of: date, matching: find.text('Sunday, December 6')),
        findsOneWidget);

    // «Следующий день» — в самом низу экрана, а не сразу под подсказкой.
    final edgeBottom = tester.getBottomLeft(
      find.byKey(const Key('flow_next_edge')),
    );
    final scrollBottom = tester.getBottomLeft(find.byType(CustomScrollView));
    expect(scrollBottom.dy - edgeBottom.dy, lessThan(1));

    // Нажатие на «Следующий день» внизу.
    await tester.tap(find.byKey(const Key('flow_next_edge')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: date, matching: find.text('Monday, December 7')),
        findsOneWidget);

    // Вернулись назад стрелкой: верхней «шапки» с надписью на экране нет.
    expect(find.byKey(const Key('flow_prev_edge')), findsNothing);
    await tester.tap(find.byKey(const Key('flow_prev')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: date, matching: find.text('Sunday, December 6')),
        findsOneWidget);

    // Протяжка снизу вверх за край списка — следующий день.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.descendant(of: date, matching: find.text('Monday, December 7')),
        findsOneWidget);

    // Протяжка сверху вниз — предыдущий.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.descendant(of: date, matching: find.text('Sunday, December 6')),
        findsOneWidget);
  });

  testWidgets('меню «⋮»: подробности задачи', (tester) async {
    final quests = QuestsStore();
    await tester.runAsync(quests.load);
    final flowWithQuests = prefsFlowStore(quests: quests);
    await tester.runAsync(flowWithQuests.load);
    flowWithQuests.addTask('2026-12-06', 'Позвонить маме');
    await tester.pumpWidget(localizedApp(FlowPage(
      flow: flowWithQuests,
      routines: routines,
      quests: quests,
      now: () => DateTime(2026, 12, 6, 9),
    )));
    await tester.pumpAndSettle();

    await _tapKey(tester, 'flow_menu_0');
    await _tapKey(tester, 'flow_details');
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Позвонить маме'), findsWidgets);
    expect(find.textContaining('Created'), findsOneWidget);
    // Из карточки можно перейти к правке квеста.
    expect(find.byKey(const Key('quest_preview_edit')), findsOneWidget);
  });

  testWidgets('«Сегодня»: просроченные и срок сегодня; галочка выполняет',
      (tester) async {
    final quests = QuestsStore();
    await tester.runAsync(quests.load);
    final flowWithQuests = prefsFlowStore(quests: quests);
    await tester.runAsync(flowWithQuests.load);
    final folder = quests.ensureFlowFolder('Задачи');
    Quest make(String id, String title, DateTime? due) => Quest(
      id: id,
      title: title,
      folderId: folder,
      dueDate: due,
      createdAt: DateTime(2026, 11, 1),
    );
    quests.addQuest(make('old', 'Старый долг', DateTime(2026, 12, 1)));
    quests.addQuest(make('now', 'На сегодня', DateTime(2026, 12, 6)));
    quests.addQuest(make('later', 'Потом', DateTime(2026, 12, 20)));
    await tester.pumpWidget(localizedApp(FlowPage(
      flow: flowWithQuests,
      routines: routines,
      quests: quests,
      now: () => DateTime(2026, 12, 6, 9),
    )));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('today_overdue')), findsOneWidget);
    expect(find.text('Старый долг'), findsOneWidget);
    expect(find.byKey(const Key('today_due')), findsOneWidget);
    expect(find.text('На сегодня'), findsOneWidget);
    expect(find.text('Потом'), findsNothing);
    // Пустой день не говорит «ничего нет», когда есть что сделать.
    expect(find.byKey(const Key('flow_empty')), findsNothing);

    await _tapKey(tester, 'today_check_old');
    expect(find.text('Старый долг'), findsNothing);
    expect(
      quests.quests.firstWhere((q) => q.id == 'old').isCompleted,
      isTrue,
    );
  });

  testWidgets('у задачи с подзадачами справа жёлтый «i»', (tester) async {
    final quests = QuestsStore();
    await tester.runAsync(quests.load);
    final flowWithQuests = prefsFlowStore(quests: quests);
    await tester.runAsync(flowWithQuests.load);
    final plain = flowWithQuests.addTask('2026-12-06', 'Без подзадач');
    final withSubs = flowWithQuests.addTask('2026-12-06', 'С подзадачами');
    final quest = quests.quests.firstWhere((q) => q.id == withSubs.questId);
    quests.updateQuest(
      quest.copyWith(checklist: [QuestChecklistItem(id: 'c1', text: 'Шаг 1')]),
    );
    await tester.pumpWidget(localizedApp(FlowPage(
      flow: flowWithQuests,
      routines: routines,
      quests: quests,
      now: () => DateTime(2026, 12, 6, 9),
    )));
    await tester.pumpAndSettle();
    expect(plain.questId, isNotNull);
    expect(find.byKey(const Key('flow_subtasks_0')), findsNothing);
    expect(find.byKey(const Key('flow_subtasks_1')), findsOneWidget);
    expect(find.text('0/1'), findsOneWidget);
    expect(find.byKey(const Key('flow_subtasks_count_0')), findsNothing);
    await _tapKey(tester, 'flow_subtasks_1');
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
