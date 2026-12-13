// test/features/quests/quests_page_test.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_edit_page.dart';

import '../../helpers/quests_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('показывает папки и добавляет новую', (tester) async {
    final page = QuestsStore();
    await pumpQuestsPage(tester, page);
    for (final name in QuestsStore.defaultFolderNames) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('0 quests'), findsNWidgets(4));
    expect(find.byType(AppBar), findsNothing);

    await tester.tap(find.byKey(const Key('quest_add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quest_new_folder')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Travel');
    // Текст должен попасть в поле до нажатия «Сохранить».
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Travel'), findsOneWidget);
    // Сохранение не ждёт экран: дожидаемся записи и читаем заново.
    final store = QuestsStore();
    await tester.runAsync(() async {
      await page.flush();
      await store.load();
    });
    expect(store.folders.last.name, 'Travel');
  });

  testWidgets('квест можно добавить прямо на первом экране', (tester) async {
    final page = QuestsStore();
    await pumpQuestsPage(tester, page);

    await tester.tap(find.byKey(const Key('quest_add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quest_new_quest')));
    await tester.pumpAndSettle();
    expect(find.byType(QuestEditPage), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Call mom');
    await tester.pump();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Квест лежит на первом экране, под папками.
    expect(find.text('Call mom'), findsOneWidget);
    expect(find.text('Q-1'), findsOneWidget);
    final store = QuestsStore();
    await tester.runAsync(() async {
      await page.flush();
      await store.load();
    });
    expect(store.questsIn(Quest.rootFolderId).single.title, 'Call mom');
  });

  testWidgets('внутри папки можно создать папку, а в ней квест', (
    tester,
  ) async {
    final page = QuestsStore();
    await pumpQuestsPage(tester, page);
    final parent = QuestsStore.defaultFolderNames.first;

    await tester.tap(find.text(parent));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, parent), findsOneWidget);

    await tester.tap(find.byKey(const Key('quest_add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quest_new_folder')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Repairs');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Repairs'), findsOneWidget);

    // Вложенная папка открывается так же.
    await tester.tap(find.text('Repairs'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Repairs'), findsOneWidget);
    expect(find.text('No quests yet'), findsOneWidget);

    // Назад в родительскую — у вложенной папки счётчик, на первом экране
    // у родителя — «1 папка».
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    expect(find.text('1 folder · 0 quests'), findsOneWidget);
    // Вложенная папка не показывается на первом экране.
    expect(find.text('Repairs'), findsNothing);

    final store = QuestsStore();
    await tester.runAsync(() async {
      await page.flush();
      await store.load();
    });
    final repairs = store.folders.firstWhere((f) => f.name == 'Repairs');
    expect(store.folderById(repairs.parentId!)?.name, parent);
  });
}
