// test/features/archive/archive_page_test.dart
//
// Вкладка «Архив»: дерево записей, поиск, меню записи, выполненные квесты;
// разделы в выпадающем списке (выбор запоминается), «Итоги» и «Всё».

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/archive/ui/archive_page.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/notes/ui/day_section.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';

import '../../helpers/routine_stores.dart';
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
      QuestFolder(id: 'f3', name: 'Repairs', parentId: 'f1', createdAt: created),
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
      Quest(
        id: 'q4',
        title: 'Glue the chair',
        folderId: 'f3',
        createdAt: created,
        isCompleted: true,
        tags: ['home'],
      ),
      Quest(
        id: 'q5',
        title: 'Call the bank',
        folderId: Quest.rootFolderId,
        createdAt: created,
        isCompleted: true,
      ),
    ]);
    return QuestsStore(folderStorage: folders, questStorage: quests);
  }

  Future<void> openSection(WidgetTester tester, String name) async {
    await tester.tap(find.byKey(const Key('archive_section')));
    await tester.pumpAndSettle();
    // Нажатие ловит InkWell меню вокруг пункта — предупреждение лишнее.
    await tester.tap(
      find.byKey(Key('archive_section_$name')).last,
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
  }

  Future<void> pump(
    WidgetTester tester, {
    List<Note>? list,
    FactsStore? facts,
    RoutinesStore? routines,
  }) async {
    final store = await tester.runAsync(questsStore);
    await tester.pumpWidget(
      localizedApp(
        Scaffold(
          body: ArchivePage(
            notes: list ?? notes,
            actions: actions(),
            questsStore: store,
            facts: facts,
            routines: routines,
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

  testWidgets('рутины: библиотека с комплексами, папками и рутинами',
      (tester) async {
    final routines = prefsRoutinesStore();
    routines.addFolder('Sport');
    routines.addRoutine('Brush teeth', ['Top', 'Bottom']);
    routines.addComplex('Evening', [routines.routines.single.id]);
    await pump(tester, routines: routines);
    await openSection(tester, 'routines');

    expect(find.byKey(const Key('routine_complexes')), findsOneWidget);
    expect(find.text('Evening'), findsOneWidget);
    expect(find.text('Sport'), findsOneWidget);
    expect(find.text('Brush teeth'), findsOneWidget);
    expect(find.text('Top, Bottom'), findsOneWidget);
    // В архиве у библиотеки нет своей шапки.
    expect(find.byType(AppBar), findsNothing);
  });

  testWidgets('нет записей — подсказка', (tester) async {
    await pump(tester, list: []);
    expect(find.text('No notes yet'), findsOneWidget);
  });

  testWidgets('квесты: выполненные и активные, по папкам, просмотр', (
    tester,
  ) async {
    await pump(tester);
    await openSection(tester, 'quests');

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Fix the door'), findsOneWidget);
    // Ещё активные квесты тоже в архиве (с пустым кружком).
    expect(find.text('Paint'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
    // Вложенная папка — с путём, квесты без папки — отдельной группой.
    expect(find.text('Home / Repairs'), findsOneWidget);
    expect(find.text('Glue the chair'), findsOneWidget);
    expect(find.text('No folder'), findsOneWidget);
    expect(find.text('Call the bank'), findsOneWidget);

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
    // Дата создания в просмотре; выполненный квест — не «Active».
    expect(find.textContaining('Created'), findsOneWidget);
    expect(find.text('Active'), findsNothing);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paint'));
    await tester.pumpAndSettle();
    expect(find.text('Active'), findsOneWidget);
    expect(find.textContaining('Created'), findsOneWidget);
  });

  testWidgets('квест в архиве: (i) — подробности, кнопка — правка', (
    tester,
  ) async {
    await pump(tester);
    await openSection(tester, 'quests');

    final info = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('archive_quest_info_'),
    );
    expect(info, findsWidgets);
    await tester.tap(info.first);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byKey(const Key('quest_preview_edit')), findsOneWidget);

    // Из окна — к правке квеста.
    await tester.tap(find.byKey(const Key('quest_preview_edit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quest_dates_info')), findsOneWidget);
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

  testWidgets(
    'итоги и «всё»: итог дня перед записями, правка, выбор помнится',
    (tester) async {
      final facts = FactsStore(clock: () => DateTime.utc(2026, 12, 6));
      await tester.runAsync(
        () => facts.setDaySummary('2026-12-05', 'Good day'),
      );
      await pump(tester, facts: facts);

      await openSection(tester, 'summaries');
      expect(find.text('05.12.2026'), findsOneWidget);
      expect(find.text('Good day'), findsOneWidget);
      await tester.tap(find.byKey(const Key('archive_summary_2026-12-05')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('day_summary_field')),
        'Great day',
      );
      await tester.tap(find.byKey(const Key('day_summary_save')));
      await tester.pumpAndSettle();
      expect(find.text('Great day'), findsOneWidget);
      expect(facts.daySummary('2026-12-05'), 'Great day');

      await openSection(tester, 'all');
      final summary = tester.getTopLeft(find.text('Great day')).dy;
      final walk = tester.getTopLeft(find.text('Walk in the park')).dy;
      final breakfast = tester.getTopLeft(find.text('Breakfast')).dy;
      expect(summary, lessThan(walk));
      expect(walk, lessThan(breakfast));
      expect(find.text('Old trip'), findsOneWidget);
      expect(
        (await SharedPreferences.getInstance()).getString('archive_section'),
        'all',
      );

      // Снова на вкладку — открыт тот же раздел.
      await tester.pumpWidget(const SizedBox());
      await pump(tester, facts: facts);
      expect(find.text('Great day'), findsOneWidget);
    },
  );

  testWidgets('итогов нет — подсказка', (tester) async {
    await pump(tester, facts: FactsStore());
    await openSection(tester, 'summaries');
    expect(find.textContaining('No summaries yet'), findsOneWidget);
  });

  testWidgets('итог недели: выбрать неделю, написать; в «Всё» — над её днями', (
    tester,
  ) async {
    final facts = FactsStore(clock: () => DateTime.utc(2026, 12, 6));
    await tester.runAsync(
      () => facts.setSummary(FactKind.yearSummary, '2025-01-01', 'Year one'),
    );
    await pump(tester, facts: facts);
    await openSection(tester, 'summaries');
    expect(find.textContaining('Year one'), findsOneWidget);

    await tester.tap(find.byKey(const Key('summary_new_week')));
    await tester.pumpAndSettle();
    // Неделя с записями 5 декабря 2026 — с понедельника 30 ноября.
    await tester.tap(find.byKey(const Key('summary_period_2026-11-30')));
    await tester.pumpAndSettle();
    expect(find.text('Week 49 · 30.11–06.12.2026'), findsOneWidget);
    expect(find.text('Notes: 2'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('day_summary_field')),
      'Busy week',
    );
    await tester.tap(find.byKey(const Key('day_summary_save')));
    await tester.pumpAndSettle();
    expect(find.text('Summary saved'), findsOneWidget);
    expect(facts.summaryOf(FactKind.weekSummary, '2026-11-30'), 'Busy week');
    expect(
      find.byKey(const Key('archive_summary_week_2026-11-30')),
      findsOneWidget,
    );
    // Новые сверху: неделя 2026 выше года 2025.
    expect(
      tester.getTopLeft(find.text('Busy week')).dy,
      lessThan(tester.getTopLeft(find.text('Year one')).dy),
    );

    await openSection(tester, 'all');
    final week = tester.getTopLeft(find.text('Busy week')).dy;
    final day = tester.getTopLeft(find.text('Saturday, December 5')).dy;
    final year = tester.getTopLeft(find.text('Year one')).dy;
    final june = tester.getTopLeft(find.text('Sunday, June 1')).dy;
    expect(week, lessThan(day));
    // Год 2025 — над его последним днём с записями (1 июня).
    expect(day, lessThan(year));
    expect(year, lessThan(june));
  });
}
