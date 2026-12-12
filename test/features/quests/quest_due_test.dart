// test/features/quests/quest_due_test.dart
//
// Срок квеста и время выполнения: JSON, «просрочен»/«сегодня»,
// отметка времени в хранилище, порядок «по сроку», редактор и карточка.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quest_settings.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/ui/quests_page.dart';

import '../../helpers/localized_app.dart';

Quest _q(String id, {DateTime? due, bool done = false}) => Quest(
      id: id,
      title: id,
      isCompleted: done,
      dueDate: due,
      folderId: Quest.rootFolderId,
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('срок хранится днём, старые квесты читаются без полей', () {
    final q = _q('a', due: DateTime(2026, 12, 5, 18, 30)).copyWith(
      completedAt: () => DateTime(2026, 12, 4, 9),
    );
    expect(q.dueDate, DateTime(2026, 12, 5));
    final json = q.toJson();
    expect(json['dueDate'], '2026-12-05');
    final back = Quest.fromJson(json);
    expect(back.dueDate, DateTime(2026, 12, 5));
    expect(back.completedAt, DateTime(2026, 12, 4, 9));

    final legacy = Quest.fromJson({
      'id': 'x',
      'title': 'x',
      'isCompleted': true,
      'createdAt': '2026-01-01T00:00:00.000',
    });
    expect(legacy.dueDate, isNull);
    expect(legacy.completedAt, isNull);
    expect(legacy.toJson().containsKey('dueDate'), isFalse);

    expect(q.copyWith(dueDate: () => null).dueDate, isNull);
  });

  test('просрочен и сегодня', () {
    final today = DateTime(2026, 12, 12, 15);
    expect(_q('a', due: DateTime(2026, 12, 11)).isOverdue(today), isTrue);
    expect(_q('a', due: DateTime(2026, 12, 12)).isOverdue(today), isFalse);
    expect(_q('a', due: DateTime(2026, 12, 12)).isDueToday(today), isTrue);
    expect(
        _q('a', due: DateTime(2026, 12, 11), done: true).isOverdue(today),
        isFalse);
    expect(_q('a').isOverdue(today), isFalse);
  });

  test('хранилище ставит и снимает время выполнения', () async {
    final store = QuestsStore();
    await store.load();
    store.addQuest(_q('a'));
    expect(store.quests.single.completedAt, isNull);

    final before = DateTime.now();
    store.updateQuest(store.quests.single.copyWith(isCompleted: true));
    final stamped = store.quests.single.completedAt;
    expect(stamped, isNotNull);
    expect(stamped!.isBefore(before), isFalse);

    // Повторное сохранение выполненного квеста время не меняет.
    store.updateQuest(store.quests.single.copyWith(title: 'b'));
    expect(store.quests.single.completedAt, stamped);

    store.updateQuest(store.quests.single.copyWith(isCompleted: false));
    expect(store.quests.single.completedAt, isNull);

    // Выполненный до появления поля — без выдуманного времени.
    store.addQuest(_q('old', done: true).copyWith(completedAt: () => null));
    final added = store.quests.last;
    expect(added.completedAt, isNotNull,
        reason: 'новый выполненный квест получает время');
    store.updateQuest(added.copyWith(completedAt: () => null, title: 'x'));
    expect(store.quests.last.completedAt, isNull);
  });

  test('порядок «по сроку»: ближайший сверху, без срока — в конце', () {
    final s = QuestSettings()..order = QuestOrder.due;
    final quests = [
      _q('none'),
      _q('late', due: DateTime(2026, 12, 20)),
      _q('soon', due: DateTime(2026, 12, 13)),
      _q('none2'),
    ];
    expect(s.arrange(quests).map((q) => q.id),
        ['soon', 'late', 'none', 'none2']);
  });

  testWidgets('карточка показывает срок, редактор ставит и убирает его',
      (tester) async {
    final today = questDay(DateTime.now());
    final store = QuestsStore();
    await tester.runAsync(() async {
      await store.load();
      store.addQuest(
          _q('Late', due: today.subtract(const Duration(days: 1))));
      store.addQuest(_q('Now', due: today));
      store.addQuest(_q('Plain'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    await tester.pumpWidget(localizedApp(const QuestsPage()));
    // Экран сам читает хранилище и настройки — по-настоящему асинхронно;
    // ждём, пока чтение закончится, и только потом рисуем кадры.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    final late = store.quests.firstWhere((q) => q.title == 'Late');
    expect(
      find.descendant(
        of: find.byKey(Key('quest_due_${late.id}')),
        matching: find.textContaining('Overdue'),
      ),
      findsOneWidget,
    );
    expect(find.text('Today'), findsOneWidget);
    final plain = store.quests.firstWhere((q) => q.title == 'Plain');
    expect(find.byKey(Key('quest_due_${plain.id}')), findsNothing);

    // Ставим срок «Plain» через выбор даты (сегодня — по умолчанию).
    await tester.tap(find.text('Plain'));
    await tester.pumpAndSettle();
    expect(find.text('No due date'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quest_due')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quest_due_clear')), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsNWidgets(2));

    // Убираем срок у «Late».
    await tester.tap(find.text('Late'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quest_due_clear')));
    await tester.pumpAndSettle();
    expect(find.text('No due date'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('quest_due_${late.id}')), findsNothing);

    // Сохранено: свежее хранилище видит те же сроки.
    final reloaded = QuestsStore();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await reloaded.load();
    });
    Quest byId(String id) => reloaded.quests.firstWhere((q) => q.id == id);
    expect(byId(plain.id).dueDate, today);
    expect(byId(late.id).dueDate, isNull);
  });
}
