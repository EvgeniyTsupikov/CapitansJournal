// test/features/quests/quest_steps_test.dart
//
// Подзадачи (чеклист): «2/3» в карточке, отметка без редактора,
// вопрос «отметить квест выполненным?» после последнего пункта,
// поле «Новый пункт» и перестановка в редакторе.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_checklist_view.dart';
import 'package:flutter_test_logger/features/quests/ui/quests_page.dart';

import '../../helpers/localized_app.dart';

QuestChecklistItem _i(String id, {bool done = false}) =>
    QuestChecklistItem(id: id, text: id, isCompleted: done);

Quest _q(String id, List<QuestChecklistItem> steps) => Quest(
      id: id,
      title: id,
      checklist: steps,
      folderId: Quest.rootFolderId,
      createdAt: DateTime(2026, 1, 1),
    );

Future<void> _open(WidgetTester tester, List<Quest> quests) async {
  await tester.runAsync(() async {
    final store = QuestsStore();
    await store.load();
    quests.forEach(store.addQuest);
    await Future<void>.delayed(const Duration(milliseconds: 10));
  });
  await tester.pumpWidget(localizedApp(const QuestsPage()));
  await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pumpAndSettle();
}

Future<QuestsStore> _reload(WidgetTester tester) async {
  final store = QuestsStore();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await store.load();
  });
  return store;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('justFinishedChecklist — только когда отметили последний пункт', () {
    final open = [_i('a', done: true), _i('b')];
    final all = [_i('a', done: true), _i('b', done: true)];
    expect(justFinishedChecklist(open, all, false), isTrue);
    expect(justFinishedChecklist(open, all, true), isFalse);
    expect(justFinishedChecklist(all, all, false), isFalse);
    expect(justFinishedChecklist(all, open, false), isFalse);
    expect(justFinishedChecklist(const [], const [], false), isFalse);
  });

  testWidgets('карточка: 1/3, отметка пунктов, последний — закрыть квест',
      (tester) async {
    await _open(tester, [
      _q('Trip', [_i('Tickets', done: true), _i('Hotel'), _i('Bag')]),
    ]);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('Hotel'), findsNothing);

    await tester.tap(find.byKey(const Key('quest_progress_Trip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quest_step_Hotel')));
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('All steps done'), findsNothing);

    await tester.tap(find.byKey(const Key('quest_step_Bag')));
    await tester.pumpAndSettle();
    expect(find.text('All steps done'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quest_complete_yes')));
    await tester.pumpAndSettle();
    expect(find.text('3/3'), findsOneWidget);

    final store = await _reload(tester);
    final trip = store.quests.single;
    expect(trip.checklist.every((i) => i.isCompleted), isTrue);
    expect(trip.isCompleted, isTrue);
    expect(trip.completedAt, isNotNull);
  });

  testWidgets('«Пока нет» — квест остаётся открытым', (tester) async {
    await _open(tester, [
      _q('Fix', [_i('Only')]),
    ]);
    await tester.tap(find.byKey(const Key('quest_progress_Fix')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quest_step_Only')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quest_complete_no')));
    await tester.pumpAndSettle();

    final store = await _reload(tester);
    expect(store.quests.single.checklist.single.isCompleted, isTrue);
    expect(store.quests.single.isCompleted, isFalse);
  });

  testWidgets('редактор: «Новый пункт» по Enter, перестановка, вопрос',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _open(tester, [_q('Plan', const [])]);

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('quest_checklist_new'));
    await tester.enterText(field, 'First');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    await tester.enterText(field, 'Second');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);
    expect(find.text('Second'), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);

    // «Second» — наверх.
    final handle = find.byIcon(Icons.drag_handle).last;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, -40));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -60));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Second')).dy,
        lessThan(tester.getTopLeft(find.text('First')).dy));

    // Отметили оба — вопрос; «Выполнен» ставит галочку квеста.
    for (final box in find.byType(Checkbox).evaluate().toList().reversed) {
      final checkbox = box.widget as Checkbox;
      if (checkbox.key is Key &&
          '${checkbox.key}'.contains('quest_checklist_check_')) {
        await tester.tap(find.byWidget(checkbox));
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('All steps done'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quest_complete_yes')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();

    final store = await _reload(tester);
    final plan = store.quests.single;
    expect(plan.checklist.map((i) => i.text), ['Second', 'First']);
    expect(plan.isCompleted, isTrue);
  });
}
