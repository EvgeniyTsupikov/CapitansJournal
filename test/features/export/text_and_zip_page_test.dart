// test/features/export/text_and_zip_page_test.dart
//
// Экраны «Экспорт текстом» (текст за период и кнопка «Копировать») и
// «Импорт из ZIP» (архив экспорта → предпросмотр → импорт без повторов),
// «Восстановить из копии» (по категориям с галочками).

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/data_restored.dart';
import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/export/ui/export_page.dart';
import 'package:flutter_test_logger/features/export/ui/text_export_page.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/import/ui/zip_import_page.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/supplements/data/supplements_store.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';

import '../../helpers/in_memory_notes.dart';
import '../../helpers/localized_app.dart';

void main() {
  useInMemoryNotes();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// Нажать и ждать в настоящем времени, пока не появится [until].
  Future<void> tapAndWait(
    WidgetTester tester,
    Finder target,
    Finder until,
  ) async {
    // Список ленивый: нижние пункты строятся только при прокрутке.
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(target);
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump(const Duration(milliseconds: 100));
        if (until.evaluate().isNotEmpty) break;
      }
    });
    await tester.pumpAndSettle();
    expect(until, findsWidgets);
  }

  testWidgets('export as text: shows the text and copies it', (tester) async {
    await tester.runAsync(() async {
      await NotesRepository.instance.add(
        Note(text: 'Утро', createdAt: DateTime(2025, 3, 14, 8)),
      );
      await NotesRepository.instance.add(
        Note(text: 'Вечер', createdAt: DateTime(2025, 3, 14, 21, 30)),
      );
    });
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(localizedApp(const ExportPage()));
    await tester.pumpAndSettle();

    await tapAndWait(
      tester,
      find.byKey(const Key('export_text')),
      find.byType(TextExportPage),
    );
    const text = '14.03.2025\n08:00: Утро\n21:30: Вечер\n';
    expect(find.text('All notes · Days: 1 · notes: 2'), findsOneWidget);
    expect(find.text(text), findsOneWidget);

    await tester.tap(find.byKey(const Key('text_export_copy')));
    await tester.pumpAndSettle();
    expect(copied, text);
    expect(find.text('Text copied'), findsOneWidget);
  });

  testWidgets('import from ZIP: preview, import, then nothing new', (
    tester,
  ) async {
    final bytes = MarkdownExport.buildZip(
      notes: [
        Note(text: 'Утро\nвторая строка', createdAt: DateTime(2025, 3, 14, 8)),
        Note(text: 'Вечер', createdAt: DateTime(2025, 3, 15, 21, 30)),
      ],
      backup: {'notes_json': '[]'},
      exportedAt: DateTime(2026, 12, 5),
    );
    final notes = NotesController(
      history: ActionLogStore(),
      trash: TrashStore(),
    );
    await tester.runAsync(notes.load);
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          notes: notes,
          pickZip: () async => ('export.zip', Uint8List.fromList(bytes)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapAndWait(
      tester,
      find.byKey(const Key('zip_import_tile')),
      find.byType(ZipImportPage),
    );
    expect(find.text('export.zip'), findsOneWidget);
    expect(
      find.text('Files with notes: 2 · other files skipped: 1'),
      findsOneWidget,
    );
    expect(find.text('New: 2'), findsOneWidget);

    await tapAndWait(
      tester,
      find.byKey(const Key('import_run')),
      find.byKey(const Key('import_report')),
    );
    expect(find.text('Notes added: 2'), findsOneWidget);
    expect(
      notes.notes.map((n) => n.text),
      containsAll(['Утро\nвторая строка', 'Вечер']),
    );

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('import_nothing_new')), findsOneWidget);
  });

  testWidgets('a file that is not a ZIP is reported', (tester) async {
    final notes = NotesController(
      history: ActionLogStore(),
      trash: TrashStore(),
    );
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          notes: notes,
          pickZip: () async =>
              ('notes.txt', Uint8List.fromList('01.12.2025'.codeUnits)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tapAndWait(
      tester,
      find.byKey(const Key('zip_import_tile')),
      find.text('Could not read the archive'),
    );
    expect(find.byType(ZipImportPage), findsNothing);
  });

  testWidgets('restore from backup: plan, restore, report, nothing new', (
    tester,
  ) async {
    final bytes = MarkdownExport.buildZip(
      notes: const [],
      backup: {
        'active_notes': [
          Note(text: 'Из копии', createdAt: DateTime(2025, 3, 14, 8)).toJson(),
        ],
        'isDarkTheme': false,
      },
      exportedAt: DateTime(2026, 12, 1, 9, 30),
    );
    final notes = NotesController(
      history: ActionLogStore(),
      trash: TrashStore(),
    );
    await tester.runAsync(notes.load);
    final restoredBefore = dataRestored.value;
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          notes: notes,
          pickZip: () async => ('old-phone.zip', Uint8List.fromList(bytes)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapAndWait(
      tester,
      find.byKey(const Key('restore_backup_tile')),
      find.byKey(const Key('restore_plan')),
    );
    expect(find.text('old-phone.zip'), findsOneWidget);
    expect(find.text('Backup from 2026-12-01 09:30'), findsOneWidget);
    expect(find.text('in backup 1 · new 1'), findsOneWidget);
    // Приложение пустое — настройки по умолчанию тоже восстанавливаются.
    expect(
      tester
          .widget<CheckboxListTile>(find.byKey(const Key('restore_settings')))
          .value,
      isTrue,
    );

    await tapAndWait(
      tester,
      find.byKey(const Key('restore_run')),
      find.byKey(const Key('restore_report')),
    );
    expect(find.text('Notes: +1'), findsOneWidget);
    expect(notes.notes.map((n) => n.text), ['Из копии']);
    expect(dataRestored.value, restoredBefore + 1);
    expect(
      (await SharedPreferences.getInstance()).getBool('isDarkTheme'),
      isFalse,
    );

    await tester.tap(find.text('Close'));
    await tester.runAsync(() async {
      for (var i = 0; i < 50; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump(const Duration(milliseconds: 100));
        if (find.byKey(const Key('restore_plan')).evaluate().isNotEmpty) break;
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('in backup 1 · new 0'), findsOneWidget);
  });

  testWidgets('restore: only the checked categories', (tester) async {
    final bytes = MarkdownExport.buildZip(
      notes: const [],
      backup: {
        'active_notes': [
          Note(text: 'Из копии', createdAt: DateTime(2025, 3, 14, 8)).toJson(),
        ],
        'supplement_categories_json': jsonEncode([
          {'id': 'min', 'name': 'Минералы'},
        ]),
      },
      exportedAt: DateTime(2026, 12, 1, 9, 30),
    );
    final notes = NotesController(
      history: ActionLogStore(),
      trash: TrashStore(),
    );
    await tester.runAsync(notes.load);
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          notes: notes,
          pickZip: () async => ('old-phone.zip', Uint8List.fromList(bytes)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tapAndWait(
      tester,
      find.byKey(const Key('restore_backup_tile')),
      find.byKey(const Key('restore_plan')),
    );
    final notesTile = find.byKey(const Key('restore_category_notes'));
    final supplementsTile = find.byKey(
      const Key('restore_category_supplements'),
    );
    expect(tester.widget<CheckboxListTile>(notesTile).value, isTrue);
    expect(tester.widget<CheckboxListTile>(supplementsTile).value, isTrue);
    // Квестов в копии нет — галочки нет.
    expect(find.byKey(const Key('restore_category_quests')), findsNothing);

    await tester.tap(notesTile);
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(notesTile).value, isFalse);
    await tapAndWait(
      tester,
      find.byKey(const Key('restore_run')),
      find.byKey(const Key('restore_report')),
    );
    expect(notes.notes, isEmpty);
    final store = SupplementsStore();
    await tester.runAsync(store.load);
    expect(store.categories.map((c) => c.name), ['Минералы']);
  });

  testWidgets('restore: warns when quests in the backup are unchecked', (
    tester,
  ) async {
    final bytes = MarkdownExport.buildZip(
      notes: const [],
      backup: {
        'quests_json': jsonEncode([
          {
            'id': 'q1',
            'title': 'Квест',
            'createdAt': '2026-01-01T10:00:00.000',
          },
        ]),
      },
      exportedAt: DateTime(2026, 12, 1, 9, 30),
    );
    final notes = NotesController(
      history: ActionLogStore(),
      trash: TrashStore(),
    );
    await tester.runAsync(notes.load);
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          notes: notes,
          pickZip: () async => ('old-phone.zip', Uint8List.fromList(bytes)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tapAndWait(
      tester,
      find.byKey(const Key('restore_backup_tile')),
      find.byKey(const Key('restore_plan')),
    );
    final quests = find.byKey(const Key('restore_category_quests'));
    expect(tester.widget<CheckboxListTile>(quests).value, isTrue);
    expect(find.byKey(const Key('restore_quests_warning')), findsNothing);
    await tester.tap(quests);
    await tester.pump();
    expect(find.byKey(const Key('restore_quests_warning')), findsOneWidget);
  });

  testWidgets('restore: a ZIP without a backup is reported', (tester) async {
    final bytes = MarkdownExport.buildZip(
      notes: [Note(text: 'Утро', createdAt: DateTime(2025, 3, 14, 8))],
      backup: null,
      exportedAt: DateTime(2026, 12, 1),
    );
    final notes = NotesController(
      history: ActionLogStore(),
      trash: TrashStore(),
    );
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          notes: notes,
          pickZip: () async => ('march.zip', Uint8List.fromList(bytes)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tapAndWait(
      tester,
      find.byKey(const Key('restore_backup_tile')),
      find.textContaining('The archive has no full backup'),
    );
  });

  testWidgets('ZIP import offers the full backup when it is there', (
    tester,
  ) async {
    final bytes = MarkdownExport.buildZip(
      notes: [Note(text: 'Утро', createdAt: DateTime(2025, 3, 14, 8))],
      backup: {'notes_json': '[]'},
      exportedAt: DateTime(2026, 12, 1),
    );
    final notes = NotesController(
      history: ActionLogStore(),
      trash: TrashStore(),
    );
    await tester.runAsync(notes.load);
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          notes: notes,
          pickZip: () async => ('export.zip', Uint8List.fromList(bytes)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tapAndWait(
      tester,
      find.byKey(const Key('zip_import_tile')),
      find.byKey(const Key('zip_import_restore')),
    );
    await tapAndWait(
      tester,
      find.byKey(const Key('zip_import_restore')),
      find.byKey(const Key('restore_plan')),
    );
  });
}
