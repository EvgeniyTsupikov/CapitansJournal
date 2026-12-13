// test/features/quests/quest_move_test.dart
//
// Перенос квеста в другую папку: хранилище, «Переместить…» в меню
// карточки и строка «Папка» в редакторе.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';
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

  test('папка переезжает со всем содержимым, без колец', () async {
    final store = QuestsStore();
    await store.load();
    store.addFolder('Home');
    final home = store.folders.last.id;
    store.addFolder('Repair', parentId: home);
    final repair = store.folders.last.id;
    store.addFolder('Paint', parentId: repair);
    final paint = store.folders.last.id;
    store.addFolder('Work');
    final work = store.folders.last.id;
    store.addQuest(_q('p', folderId: paint));

    // Нельзя в себя и во вложенные.
    expect(store.canMoveFolder(home, home), isFalse);
    expect(store.canMoveFolder(home, paint), isFalse);
    store.moveFolderTo(home, paint);
    expect(store.folderById(home)!.parentId, isNull);

    store.moveFolderTo(repair, work);
    expect(store.folderPath(paint), 'Work / Repair / Paint');
    expect(store.questsIn(paint).single.id, 'p');
    expect(store.questCount(work), 1);
    expect(store.questCount(home), 0);
    expect(store.foldersIn(work).single.id, repair);

    store.moveFolderTo(repair, null);
    expect(store.foldersIn(null).last.id, repair);
    expect(store.folderPath(paint), 'Repair / Paint');

    await store.flush();
    final saved = QuestsStore();
    await saved.load();
    expect(saved.folderById(repair)!.parentId, isNull);
  });

  testWidgets('«Переместить…» у папки: себя и вложенные выбрать нельзя',
      (tester) async {
    final store = QuestsStore();
    // Папки — именно этого теста: в базе могут остаться папки прошлых
    // тестов с теми же названиями, а список выбора — длиннее экрана.
    late QuestFolder home, inner, work;
    await tester.runAsync(() async {
      await store.load();
      store.addFolder('Home');
      home = store.folders.last;
      store.addFolder('Inner', parentId: home.id);
      inner = store.folders.last;
      store.addFolder('Work');
      work = store.folders.last;
      await store.flush();
    });
    await tester.pumpWidget(localizedApp(QuestsPage(store: store)));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('quest_folder_menu_${home.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move…'));
    await tester.pumpAndSettle();
    expect(find.text('Move folder'), findsOneWidget);
    expect(find.byKey(Key('quest_folder_option_${home.id}')), findsNothing);
    expect(find.byKey(Key('quest_folder_option_${inner.id}')), findsNothing);
    final workOption = find.byKey(Key('quest_folder_option_${work.id}'));
    await tester.scrollUntilVisible(
      workOption,
      100,
      scrollable: find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(workOption);
    await tester.pumpAndSettle();

    expect(find.byKey(Key('quest_folder_menu_${home.id}')), findsNothing);
    expect(find.text('Moved to Work'), findsOneWidget);
    expect(store.folderPath(inner.id), 'Work / Home / Inner');
  });

  testWidgets('«Переместить…» в меню и «Папка» в редакторе', (tester) async {
    final store = QuestsStore();
    await tester.runAsync(() async {
      await store.load();
      store.addFolder('Work');
      store.addQuest(_q('Task'));
      await store.flush();
    });
    final work = store.folders.last;
    await tester.pumpWidget(localizedApp(QuestsPage(store: store)));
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
      await store.flush();
      await reloaded.load();
    });
    expect(reloaded.quests.single.folderId, Quest.rootFolderId);
  });
}
