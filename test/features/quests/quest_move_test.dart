// test/features/quests/quest_move_test.dart
//
// Перенос квеста в другую папку: хранилище, «Переместить…» в меню
// карточки и строка «Папка» в редакторе.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/ui/quests_page.dart';

import '../../helpers/localized_app.dart';

Quest _q(String id, {String folderId = Quest.rootFolderId}) => Quest(
      id: id,
      title: id,
      folderId: folderId,
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('moveQuest и folderDepth', () async {
    final store = QuestsStore();
    await store.load();
    store.addFolder('Work');
    final work = store.folders.last;
    store.addFolder('Inner', parentId: work.id);
    final inner = store.folders.last;
    expect(store.folderDepth(work.id), 0);
    expect(store.folderDepth(inner.id), 1);

    store.addQuest(_q('a'));
    store.moveQuest('a', inner.id);
    expect(store.quests.single.folderId, inner.id);
    expect(store.quests.single.number, 1, reason: 'номер не меняется');
    expect(store.questsIn(inner.id).single.id, 'a');

    store.moveQuest('a', 'missing');
    expect(store.quests.single.folderId, inner.id);

    store.moveQuest('a', Quest.rootFolderId);
    expect(store.questsIn(Quest.rootFolderId).single.id, 'a');
  });

  testWidgets('«Переместить…» в меню и «Папка» в редакторе', (tester) async {
    final store = QuestsStore();
    await tester.runAsync(() async {
      await store.load();
      store.addFolder('Work');
      store.addQuest(_q('Task'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    final work = store.folders.last;
    await tester.pumpWidget(localizedApp(const QuestsPage()));
    // Экран сам читает хранилище и настройки — по-настоящему асинхронно;
    // ждём, пока чтение закончится, и только потом рисуем кадры.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Из меню карточки — в «Work».
    final card = find.byKey(const Key('quest_Task'));
    await tester.tap(find.descendant(
        of: card, matching: find.byType(PopupMenuButton<String>)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move…'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ListTile>(
              find.byKey(const Key('quest_folder_option_root')))
          .selected,
      isTrue,
    );
    await tester.tap(find.byKey(Key('quest_folder_option_${work.id}')));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    expect(find.text('Moved to Work'), findsOneWidget);

    // В папке «Work» — открываем редактор и возвращаем «Без папки».
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quest_Task')), findsOneWidget);
    await tester.tap(find.text('Task'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
          of: find.byKey(const Key('quest_folder')),
          matching: find.text('Work')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('quest_folder')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quest_folder_option_root')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quest_Task')), findsNothing);

    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quest_Task')), findsOneWidget);

    final reloaded = QuestsStore();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await reloaded.load();
    });
    expect(reloaded.quests.single.folderId, Quest.rootFolderId);
  });
}
