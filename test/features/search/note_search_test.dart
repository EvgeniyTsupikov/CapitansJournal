// test/features/search/note_search_test.dart
//
// Поиск по записям: регистр и «ё» не важны, все слова запроса, части
// слов, новые сверху, места для подсветки; кусок текста вокруг
// совпадения. Экран: пустой запрос — подсказка, найдено — список, нажатие
// — запись целиком с подсветкой, правка записи видна сразу.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/search/data/note_search.dart';
import 'package:flutter_test_logger/features/search/ui/search_page.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';

import '../../helpers/in_memory_notes.dart';
import '../../helpers/localized_app.dart';

Note _note(String text, int day) =>
    Note(text: text, createdAt: DateTime(2026, 12, day, 9, 5));

void main() {
  final notes = [
    _note('Ёлка в парке, ёжик', 1),
    _note('Купил ёлку и гирлянду', 3),
    _note('Парк закрыт', 2),
  ];

  test('all words, any case, ё = е, newest first', () {
    expect(searchNotes(notes, '').map((m) => m.note.text), isEmpty);
    expect(searchNotes(notes, 'ЕЛК').map((m) => m.note.text), [
      'Купил ёлку и гирлянду',
      'Ёлка в парке, ёжик',
    ]);
    expect(searchNotes(notes, 'парк елка').map((m) => m.note.text), [
      'Ёлка в парке, ёжик',
    ]);
    expect(searchNotes(notes, 'снег'), isEmpty);
    expect(searchNotes(notes, 'е').first.ranges, isNotEmpty);
  });

  test('ranges point at the text; overlapping ones merge', () {
    final m = searchNotes([_note('Ёжик и ёлка', 1)], 'ёж ёжик ёл').single;
    expect(m.ranges, [(0, 4), (7, 9)]);
    expect(m.note.text.substring(0, 4), 'Ёжик');
  });

  test('a snippet around the first match', () {
    final long = '${'а' * 100} цель ${'б' * 100}';
    final (text, ranges) = searchSnippet(long, [(101, 105)], length: 50);
    expect(text, startsWith('…'));
    expect(text, endsWith('…'));
    expect(text.substring(ranges.single.$1, ranges.single.$2), 'цель');
    final (short, shortRanges) = searchSnippet('коротко', [(0, 3)]);
    expect(short, 'коротко');
    expect(shortRanges, [(0, 3)]);
  });

  group('screen', () {
    useInMemoryNotes();
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('type, see results, open a note, edits show up', (
      tester,
    ) async {
      final controller = NotesController(
        history: ActionLogStore(),
        trash: TrashStore(),
      );
      await tester.runAsync(() async {
        for (final n in notes) {
          await NotesRepository.instance.add(n);
        }
        await controller.load();
      });
      await tester.pumpWidget(
        localizedApp(SearchPage(notes: controller), locale: const Locale('ru')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Введите слово'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('search_field')), 'елк');
      await tester.pump();
      expect(find.text('Найдено 2 записи'), findsOneWidget);
      expect(find.text('2026-12-03 09:05'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('search_field')), 'снег');
      await tester.pump();
      expect(find.byKey(const Key('search_nothing')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('search_field')), 'гирлянд');
      await tester.pump();
      expect(find.text('Найдена 1 запись'), findsOneWidget);
      await tester.tap(find.byKey(const Key('search_result_0')));
      await tester.pumpAndSettle();
      String shown() => tester
          .widget<SelectableText>(find.byKey(const Key('note_view_text')))
          .textSpan!
          .toPlainText();
      expect(shown(), 'Купил ёлку и гирлянду');

      await tester.runAsync(
        () async => controller.updateText(
          controller.notes.firstWhere((n) => n.text.contains('гирлянд')),
          'Купил ёлку, гирлянду и шары',
        ),
      );
      // Запись в «Историю» — до закрытия базы теста.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      expect(shown(), 'Купил ёлку, гирлянду и шары');
    });
  });
}
