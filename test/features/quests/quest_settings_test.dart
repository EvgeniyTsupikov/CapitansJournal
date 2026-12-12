// test/features/quests/quest_settings_test.dart
//
// «Настройки квестов»: порядок, скрытие выполненных и «выполненные
// в конце», номер и теги, приоритет нового квеста; кнопка внизу слева
// и сохранение.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quest_settings.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_edit_page.dart';
import 'package:flutter_test_logger/features/quests/ui/quests_page.dart';

import '../../helpers/localized_app.dart';

Quest _q(
  String id, {
  QuestPriority priority = QuestPriority.medium,
  bool done = false,
}) =>
    Quest(
      id: id,
      title: id,
      priority: priority,
      isCompleted: done,
      folderId: Quest.rootFolderId,
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('порядок и выполненные', () {
    final quests = [
      _q('a', priority: QuestPriority.low),
      _q('b', done: true, priority: QuestPriority.high),
      _q('c', priority: QuestPriority.high),
      _q('d'),
    ];
    final s = QuestSettings();
    expect(s.arrange(quests).map((q) => q.id), ['a', 'b', 'c', 'd']);

    s.order = QuestOrder.newest;
    expect(s.arrange(quests).map((q) => q.id), ['d', 'c', 'b', 'a']);

    s.order = QuestOrder.priority;
    expect(s.arrange(quests).map((q) => q.id), ['b', 'c', 'd', 'a']);

    s.completedLast = true;
    expect(s.arrange(quests).map((q) => q.id), ['c', 'd', 'a', 'b']);

    s.showCompleted = false;
    expect(s.arrange(quests).map((q) => q.id), ['c', 'd', 'a']);
  });

  test('сохраняются и читаются; испорченная строка — по умолчанию',
      () async {
    final s = QuestSettings();
    await s.update((s) {
      s.showCompleted = false;
      s.order = QuestOrder.priority;
      s.showNumber = false;
      s.defaultPriority = QuestPriority.high;
    });
    final loaded = QuestSettings();
    await loaded.load();
    expect(loaded.showCompleted, isFalse);
    expect(loaded.order, QuestOrder.priority);
    expect(loaded.showNumber, isFalse);
    expect(loaded.showTags, isTrue);
    expect(loaded.defaultPriority, QuestPriority.high);

    SharedPreferences.setMockInitialValues({QuestSettings.prefsKey: '{oops'});
    final broken = QuestSettings();
    await broken.load();
    expect(broken.showCompleted, isTrue);
  });

  testWidgets('кнопка внизу слева открывает настройки, они применяются',
      (tester) async {
    final store = QuestsStore();
    await tester.runAsync(() async {
      await store.load();
      store.addQuest(_q('Open').copyWith(tags: ['health']));
      store.addQuest(_q('Done', done: true));
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    await tester.pumpWidget(localizedApp(const QuestsPage()));
    // Экран сам читает хранилище и настройки — по-настоящему асинхронно;
    // ждём, пока чтение закончится, и только потом рисуем кадры.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Q-1'), findsOneWidget);
    expect(find.text('#health'), findsOneWidget);

    // Кнопка слева от «+».
    final settings = tester.getCenter(find.byKey(const Key('quest_settings')));
    final add = tester.getCenter(find.byKey(const Key('quest_add')));
    expect(settings.dx, lessThan(add.dx));

    await tester.tap(find.byKey(const Key('quest_settings')));
    await tester.pumpAndSettle();
    expect(find.text('Quest settings'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quest_settings_show_completed')));
    await tester.tap(find.byKey(const Key('quest_settings_show_number')));
    await tester.tap(find.byKey(const Key('quest_settings_show_tags')));
    // Выбор приоритета — внизу списка.
    await tester.scrollUntilVisible(
      find.byKey(const Key('quest_settings_priority')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('High'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();

    expect(find.text('Done'), findsNothing);
    expect(find.byKey(const Key('quests_hidden')), findsOneWidget);
    expect(find.text('1 completed quest hidden'), findsOneWidget);
    expect(find.text('Q-1'), findsNothing);
    expect(find.text('#health'), findsNothing);

    // Новый квест — с выбранным приоритетом.
    await tester.tap(find.byKey(const Key('quest_add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quest_new_quest')));
    await tester.pumpAndSettle();
    final edit = tester.widget<QuestEditPage>(find.byType(QuestEditPage));
    expect(edit.quest.priority, QuestPriority.high);

    final saved = QuestSettings();
    await tester.runAsync(saved.load);
    expect(saved.showCompleted, isFalse);
  });
}
