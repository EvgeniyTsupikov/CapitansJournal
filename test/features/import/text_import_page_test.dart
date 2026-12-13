// test/features/import/text_import_page_test.dart
//
// Экран «Импорт текстом»: разбор, предпросмотр, импорт, отчёт в
// системном журнале; повторный импорт ничего не дублирует.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/export/ui/export_page.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/import/ui/text_import_page.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/system_log/data/system_log_store.dart';
import 'package:flutter_test_logger/features/system_log/ui/system_log_page.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';

import '../../helpers/in_memory_notes.dart';
import '../../helpers/localized_app.dart';

const _month =
    '01.12.2025\n'
    '09:41: Проснулся\n'
    '11:33: Самолёт\n'
    'вторая строка\n'
    '02.12.2025\n'
    '08:10: Утро\n';

void main() {
  useInMemoryNotes();

  late NotesController notes;
  late SystemLogStore log;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    notes = NotesController(history: ActionLogStore(), trash: TrashStore());
    log = SystemLogStore();
  });

  Future<void> show(WidgetTester tester) async {
    await tester.runAsync(notes.load);
    await tester.pumpWidget(
      localizedApp(TextImportPage(notes: notes, systemLog: log)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> check(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const Key('import_text_field')), text);
    await tester.pump();
    await tester.tap(find.byKey(const Key('import_check')));
    await tester.pumpAndSettle();
  }

  Future<void> runImport(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byKey(const Key('import_run')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Предпросмотр — один блок: кнопка может быть уже построена, но
    // ещё за краем экрана.
    await tester.ensureVisible(find.byKey(const Key('import_run')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('import_run')));
      // Сохранение в базу идёт по-настоящему асинхронно.
      for (
        var i = 0;
        i < 50 && find.byKey(const Key('import_report')).evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
  }

  testWidgets('previews, imports and logs a report without note text', (
    tester,
  ) async {
    await show(tester);
    await check(tester, _month);

    expect(find.byKey(const Key('import_preview')), findsOneWidget);
    expect(find.text('Days: 2 · notes: 3'), findsWidgets);
    // Даты цифрами — год, месяц, день, на любом языке.
    expect(find.text('Period: 2025-12-01 — 2025-12-02'), findsOneWidget);
    expect(find.text('New: 3'), findsOneWidget);
    expect(find.text('Already there, skipped: 0'), findsOneWidget);

    await runImport(tester);
    expect(find.byKey(const Key('import_report')), findsOneWidget);
    expect(find.text('Notes added: 3'), findsOneWidget);

    expect(notes.notes.map((n) => (n.createdAt, n.text)), [
      (DateTime(2025, 12, 2, 8, 10), 'Утро'),
      (DateTime(2025, 12, 1, 11, 33), 'Самолёт\nвторая строка'),
      (DateTime(2025, 12, 1, 9, 41), 'Проснулся'),
    ]);
    final saved = await tester.runAsync(NotesRepository.instance.loadAll);
    expect(saved, hasLength(3));

    final event = log.events.single;
    expect(event.kind, SystemEventKind.textImport);
    expect(event.data['added'], 3);
    expect(jsonEncode(event.data), isNot(contains('Утро')));

    // Журнал переживает перезапуск.
    final reloaded = SystemLogStore();
    await tester.runAsync(reloaded.load);
    expect(reloaded.events.single.data['added'], 3);

    // Повторный импорт того же текста: новых нет.
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('import_nothing_new')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await check(tester, _month);
    expect(find.text('Already there, skipped: 3'), findsOneWidget);
    expect(find.byKey(const Key('import_run')), findsNothing);
  });

  testWidgets('says when no notes are found', (tester) async {
    await show(tester);
    await check(tester, 'просто текст');
    expect(find.byKey(const Key('import_no_notes')), findsOneWidget);
    expect(find.textContaining('Line 1'), findsOneWidget);
  });

  testWidgets('system log page shows import reports', (tester) async {
    await tester.runAsync(
      () => log.add(SystemEventKind.textImport, {
        'source': 'paste',
        'days': 2,
        'first_day': '2025-12-01',
        'last_day': '2025-12-02',
        'found': 3,
        'added': 2,
        'duplicates': 1,
        'failed': 0,
        'warnings': 1,
        'warning_lines': [
          {'line': 4, 'issue': 'badDate'},
        ],
      }),
    );
    await tester.pumpWidget(localizedApp(SystemLogPage(store: log)));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Import from text'), findsOneWidget);
    expect(find.text('Notes added: 2'), findsOneWidget);
    expect(find.text('Line 4: no such date'), findsOneWidget);
  });

  testWidgets('import lives in the Import & export menu', (tester) async {
    await tester.pumpWidget(localizedApp(ExportPage(notes: notes)));
    await tester.pumpAndSettle();
    expect(find.text('Save ZIP to device'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('text_import_tile')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('text_import_tile')));
    await tester.pumpAndSettle();
    expect(find.byType(TextImportPage), findsOneWidget);
  });
}
