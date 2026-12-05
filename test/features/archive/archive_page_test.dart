// test/features/archive/archive_page_test.dart
//
// Вкладка «Архив»: дерево записей, поиск, меню записи и выполненные квесты.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/archive/ui/archive_page.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/notes/ui/day_section.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';

import '../../helpers/localized_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final notes = [
    Note(text: 'Breakfast', createdAt: DateTime(2026, 12, 5, 8, 15)),
    Note(text: 'Walk in the park', createdAt: DateTime(2026, 12, 5, 18)),
    Note(text: 'Old trip', createdAt: DateTime(2025, 6, 1, 10)),
  ];

  final deleted = <Note>[];
  NoteActions actions() => NoteActions(
    onEdit: (_) {},
    onCopy: (_) {},
    onChangeDate: (_) {},
    onChangeTime: (_) {},
    onDelete: deleted.add,
  );

  Future<QuestsStore> questsStore() async {
    final folders = JsonListStore<QuestFolder>(
      key: 'test_folders',
      fromJson: QuestFolder.fromJson,
      toJson: (f) => f.toJson(),
    );
    final quests = JsonListStore<Quest>(
      key: 'test_quests',
      fromJson: Quest.fromJson,
      toJson: (q) => q.toJson(),
    );
    final created = DateTime(2026, 1, 1);
    await folders.save([
      QuestFolder(id: 'f1', name: 'Home', createdAt: created),
      QuestFolder(id: 'f2', name: 'Work', createdAt: created),
    ]);
    await quests.save([
      Quest(
        id: 'q1',
        title: 'Fix the door',
        folderId: 'f1',
        createdAt: created,
        isCompleted: true,
        priority: QuestPriority.high,
        notes: 'Bought new hinges',
        checklist: [
          QuestChecklistItem(id: 'c1', text: 'Screws', isCompleted: true),
        ],
      ),
      Quest(id: 'q2', title: 'Paint', folderId: 'f1', createdAt: created),
      Quest(id: 'q3', title: 'Report', folderId: 'f2', createdAt: created),
    ]);
    return QuestsStore(folderStorage: folders, questStorage: quests);
  }

  Future<void> pump(WidgetTester tester, {List<Note>? list}) async {
    final store = await tester.runAsync(questsStore);
    await tester.pumpWidget(
      localizedApp(
        Scaffold(
          body: ArchivePage(
            notes: list ?? notes,
            actions: actions(),
            questsStore: store,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('записи деревом: свежий год и месяц раскрыты', (tester) async {
    await pump(tester);
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);
    expect(find.text('December'), findsOneWidget);
    // Год: месяцы, дни, записи; месяц: дни, записи; день: записи.
    expect(find.text('1 month, 1 day, 2 notes'), findsOneWidget);
    expect(find.text('1 day, 2 notes'), findsOneWidget);
    expect(find.text('2 notes'), findsOneWidget);
    expect(find.text('Saturday, December 5'), findsOneWidget);

    // День раскрывается по нажатию.
    expect(find.text('Breakfast'), findsNothing);
    await tester.tap(find.text('Saturday, December 5'));
    await tester.pumpAndSettle();
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('08:15'), findsOneWidget);
  });

  testWidgets('поиск показывает найденные записи с датой', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'park');
    await tester.pumpAndSettle();
    expect(find.text('Walk in the park'), findsOneWidget);
    expect(find.text('Saturday, December 5, 2026'), findsOneWidget);
    expect(find.text('Breakfast'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();
    expect(find.text('2026'), findsOneWidget);
  });

  testWidgets('меню записи — те же действия, что в «Заметках»', (tester) async {
    deleted.clear();
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'Old');
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Old trip'));
    await tester.pumpAndSettle();
    expect(find.text('Change Date'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(deleted.single.text, 'Old trip');
  });

  testWidgets('нет записей — подсказка', (tester) async {
    await pump(tester, list: []);
    expect(find.text('No notes yet'), findsOneWidget);
  });

  testWidgets('квесты: только выполненные, по папкам, просмотр', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Quests'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Fix the door'), findsOneWidget);
    expect(find.text('Paint'), findsNothing);
    expect(find.text('Work'), findsNothing);

    await tester.tap(find.text('Fix the door'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
    expect(find.text('Bought new hinges'), findsWidgets);
    expect(find.text('Screws'), findsOneWidget);
    // Только просмотр: полей ввода и кнопки «Сохранить» нет.
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      findsNothing,
    );
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('счётчики: порядок и скрытые — из настроек', (tester) async {
    SharedPreferences.setMockInitialValues({
      'archive_counters_order': ['notes', 'days', 'months'],
      'archive_counters_hidden': ['days'],
    });
    await pump(tester);
    expect(find.text('2 notes, 1 month'), findsOneWidget); // год
    expect(find.text('1 month, 1 day, 2 notes'), findsNothing);
  });
}
