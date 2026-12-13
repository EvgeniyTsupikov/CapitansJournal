// test/app/day_summary_and_search_test.dart
//
// Главный экран: ⓘ у дня — «Итог дня» (сохраняется, значок закрашен,
// переживает перезапуск, стирается пустым); лупа в шапке — поиск по
// записям и переход к записи.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';

import '../helpers/in_memory_notes.dart';

void main() {
  useInMemoryNotes();

  setUp(() => SharedPreferences.setMockInitialValues({'welcome_shown': true}));

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
  }

  Future<void> addNote(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).first, text);
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
  }

  testWidgets('day summary: write, see the mark, keep after restart', (
    tester,
  ) async {
    await start(tester);
    await addNote(tester, 'Утро');
    final info = find.byKey(
      Key('day_info_${formatDayKey(dayKey(DateTime.now()))}'),
    );
    expect(
      find.descendant(of: info, matching: find.byIcon(Icons.info_outline)),
      findsOneWidget,
    );

    await tester.tap(info);
    await tester.pumpAndSettle();
    expect(find.text('Итог дня'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('day_summary_field')),
      '  Хороший день  ',
    );
    await tester.tap(find.byKey(const Key('day_summary_save')));
    await tester.pumpAndSettle();
    expect(find.text('Итог дня сохранён'), findsOneWidget);
    expect(
      find.descendant(of: info, matching: find.byIcon(Icons.info)),
      findsOneWidget,
    );

    // Перезапуск: итог читается из базы.
    await tester.pumpWidget(const SizedBox());
    await start(tester);
    await tester.tap(info);
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(
      find.byKey(const Key('day_summary_field')),
    );
    expect(field.controller!.text, 'Хороший день');

    // Пустой — итог стёрт.
    await tester.enterText(find.byKey(const Key('day_summary_field')), '');
    await tester.tap(find.byKey(const Key('day_summary_save')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: info, matching: find.byIcon(Icons.info_outline)),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('search from the app bar opens the note', (tester) async {
    await start(tester);
    await addNote(tester, 'Купил ёлку');
    await addNote(tester, 'Гулял в парке');

    await tester.tap(find.byKey(const Key('search_button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search_field')), 'Елк');
    await tester.pump();
    expect(find.text('Найдена 1 запись'), findsOneWidget);
    await tester.tap(find.byKey(const Key('search_result_0')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SelectableText>(find.byKey(const Key('note_view_text')))
          .textSpan!
          .toPlainText(),
      'Купил ёлку',
    );
    // Меню действий с записью — как в «Архиве».
    await tester.tap(find.byKey(const Key('note_view_actions')));
    await tester.pumpAndSettle();
    expect(find.text('Редактировать текст'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
