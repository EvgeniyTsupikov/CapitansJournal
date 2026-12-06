// test/features/export/export_page_test.dart
//
// «Сохранить ZIP на устройстве»: архив уходит в диалог «Сохранить как»
// без отправки; после сохранения — сообщение, после отмены — ничего.
// «Что экспортировать»: галочки категорий запоминаются и меняют копию.

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/export/ui/export_page.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

import '../../helpers/in_memory_notes.dart';
import '../../helpers/localized_app.dart';

void main() {
  useInMemoryNotes();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> tapSave(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('export_save')));
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
        if (find.byType(SnackBar).evaluate().isNotEmpty) break;
      }
    });
    await tester.pump();
  }

  testWidgets('saves the ZIP to a chosen place without sharing', (
    tester,
  ) async {
    await tester.runAsync(
      () => NotesRepository.instance.add(
        Note(text: 'Утро', createdAt: DateTime(2026, 12, 5, 8)),
      ),
    );
    String? savedName;
    Uint8List? savedBytes;
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          saveFile: (name, bytes) async {
            savedName = name;
            savedBytes = bytes;
            return true;
          },
        ),
      ),
    );
    await tapSave(tester);

    expect(savedName, matches(RegExp(r'^captains-journal-export-.*\.zip$')));
    final files = ZipDecoder().decodeBytes(savedBytes!).map((f) => f.name);
    expect(files, contains('CapitansJournal/2026-12-05.md'));
    expect(find.text('Saved: $savedName'), findsOneWidget);
  });

  testWidgets('says nothing when saving is cancelled', (tester) async {
    await tester.runAsync(
      () => NotesRepository.instance.add(
        Note(text: 'Утро', createdAt: DateTime(2026, 12, 5, 8)),
      ),
    );
    var asked = false;
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          saveFile: (name, bytes) async {
            asked = true;
            return false;
          },
        ),
      ),
    );
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('export_save')));
      for (var i = 0; i < 100 && !asked; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
    expect(asked, isTrue);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('folder structure choice is saved and used in the ZIP', (
    tester,
  ) async {
    await tester.runAsync(
      () => NotesRepository.instance.add(
        Note(text: 'Утро', createdAt: DateTime(2025, 12, 1, 8)),
      ),
    );
    Uint8List? savedBytes;
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          saveFile: (name, bytes) async {
            savedBytes = bytes;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export_layout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('export_layout_byYearMonth')));
    await tester.pumpAndSettle();
    expect(find.textContaining('By year and month'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('export_layout'),
      'byYearMonth',
    );

    await tapSave(tester);
    final files = ZipDecoder().decodeBytes(savedBytes!).map((f) => f.name);
    expect(files, contains('2025/2025.12/01.md'));
    expect(files, contains('backup/shared_preferences.json'));
  });

  testWidgets('chosen categories are saved and shape the backup', (
    tester,
  ) async {
    await tester.runAsync(
      () => NotesRepository.instance.add(
        Note(text: 'Утро', createdAt: DateTime(2025, 12, 1, 8)),
      ),
    );
    SharedPreferences.setMockInitialValues({'isDarkTheme': true});
    Uint8List? savedBytes;
    await tester.pumpWidget(
      localizedApp(
        ExportPage(
          saveFile: (name, bytes) async {
            savedBytes = bytes;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('All data'), findsOneWidget);

    await tester.tap(find.byKey(const Key('export_categories')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export_category_notes')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('export_categories_save')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Trash, Quests and folders'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getStringList(
        'export_categories',
      ),
      isNot(contains('notes')),
    );

    await tapSave(tester);
    final archive = ZipDecoder().decodeBytes(savedBytes!);
    final names = archive.map((f) => f.name).toList();
    // Без записей — без файлов дней, но с копией (настройки).
    expect(names, ['backup/shared_preferences.json']);
    final json =
        jsonDecode(utf8.decode(archive.first.content as List<int>))
            as Map<String, dynamic>;
    final data = json['data'] as Map<String, dynamic>;
    expect(data.containsKey('active_notes'), isFalse);
    expect(data['isDarkTheme'], isTrue);

    // Ничего не выбрано — сообщение, без сохранения.
    savedBytes = null;
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .clearSnackBars();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export_categories')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export_category_all')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('export_category_all')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('export_categories_save')));
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(savedBytes, isNull);
    expect(find.text('Nothing chosen to export'), findsOneWidget);
  });

  group('period', () {
    Future<void> addNotes(WidgetTester tester) => tester.runAsync(() async {
      for (final n in [
        Note(text: 'Февраль', createdAt: DateTime(2025, 2, 10, 8)),
        Note(text: 'Март', createdAt: DateTime(2025, 3, 14, 8)),
        Note(text: 'Прошлый год', createdAt: DateTime(2024, 3, 14, 8)),
      ]) {
        await NotesRepository.instance.add(n);
      }
    });

    /// Выбор периода ждёт записи из базы, поэтому весь диалог идёт
    /// в настоящем времени: нажатие, затем кадры, пока не появится [until].
    Future<void> tapAndWait(
      WidgetTester tester,
      Finder target,
      Finder until,
    ) async {
      await tester.runAsync(() async {
        await tester.tap(target);
        for (var i = 0; i < 100; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump(const Duration(milliseconds: 100));
          if (until.evaluate().isNotEmpty) break;
        }
      });
      expect(until, findsWidgets);
    }

    Future<void> openPeriod(WidgetTester tester) => tapAndWait(
      tester,
      find.byKey(const Key('export_period')),
      find.byKey(const ValueKey('export_period_all')),
    );

    Future<void> choose(WidgetTester tester, Finder option, Finder until) =>
        tapAndWait(tester, option, until);

    testWidgets('month: only that month, without the full backup', (
      tester,
    ) async {
      await addNotes(tester);
      String? savedName;
      Uint8List? savedBytes;
      await tester.pumpWidget(
        localizedApp(
          ExportPage(
            saveFile: (name, bytes) async {
              savedName = name;
              savedBytes = bytes;
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('All notes'), findsOneWidget);

      await openPeriod(tester);
      await choose(
        tester,
        find.byKey(const ValueKey('export_period_month')),
        find.byKey(const Key('export_month_prev_year')),
      );
      // Год стрелками: от текущего назад до 2025.
      final years = DateTime.now().year - 2025;
      for (var i = 0; i < years; i++) {
        await tester.tap(find.byKey(const Key('export_month_prev_year')));
        await tester.pump();
      }
      await choose(
        tester,
        find.byKey(const ValueKey('export_month_3')),
        find.textContaining('March 2025'),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('March 2025'), findsOneWidget);
      expect(find.textContaining('without the full backup'), findsOneWidget);

      await tapSave(tester);
      expect(savedName, 'captains-journal-export-2025-03.zip');
      final files = ZipDecoder()
          .decodeBytes(savedBytes!)
          .map((f) => f.name)
          .toList();
      expect(files, ['CapitansJournal/2025-03-14.md']);
    });

    testWidgets('year lists years with notes; empty period says so', (
      tester,
    ) async {
      await addNotes(tester);
      var saved = false;
      await tester.pumpWidget(
        localizedApp(
          ExportPage(
            saveFile: (name, bytes) async {
              saved = true;
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openPeriod(tester);
      await choose(
        tester,
        find.byKey(const ValueKey('export_period_year')),
        find.byKey(const ValueKey('export_year_2024')),
      );
      expect(find.byKey(const ValueKey('export_year_2025')), findsOneWidget);
      final current = DateTime.now().year;
      await choose(
        tester,
        find.byKey(ValueKey('export_year_$current')),
        find.textContaining('without the full backup'),
      );
      await tester.pumpAndSettle();

      await tapSave(tester);
      expect(saved, isFalse);
      expect(find.text('No notes in the selected period'), findsOneWidget);
    });

    testWidgets('back to all notes includes the full backup', (tester) async {
      await addNotes(tester);
      Uint8List? savedBytes;
      await tester.pumpWidget(
        localizedApp(
          ExportPage(
            saveFile: (name, bytes) async {
              savedBytes = bytes;
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openPeriod(tester);
      await choose(
        tester,
        find.byKey(const ValueKey('export_period_year')),
        find.byKey(const ValueKey('export_year_2024')),
      );
      await choose(
        tester,
        find.byKey(const ValueKey('export_year_2024')),
        find.textContaining('without the full backup'),
      );
      await tester.pumpAndSettle();
      await openPeriod(tester);
      await choose(
        tester,
        find.byKey(const ValueKey('export_period_all')),
        find.text('All notes'),
      );
      await tester.pumpAndSettle();

      await tapSave(tester);
      final files = ZipDecoder()
          .decodeBytes(savedBytes!)
          .map((f) => f.name)
          .toList();
      expect(files, hasLength(4));
      expect(files, contains('backup/shared_preferences.json'));
    });
  });
}
