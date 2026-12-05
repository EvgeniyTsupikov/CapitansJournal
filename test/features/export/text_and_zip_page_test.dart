// test/features/export/text_and_zip_page_test.dart
//
// Экраны «Экспорт текстом» (текст за период и кнопка «Копировать») и
// «Импорт из ZIP» (архив экспорта → предпросмотр → импорт без повторов).

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/export/ui/export_page.dart';
import 'package:flutter_test_logger/features/export/ui/text_export_page.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/import/ui/zip_import_page.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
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
      scrollable: find.byType(Scrollable).last,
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
}
