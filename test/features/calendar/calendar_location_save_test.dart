// test/features/calendar/calendar_location_save_test.dart
//
// Локация, выбранная в календаре, сохраняется фактом «указано вами»
// (текст записи не меняется) и переживает перезапуск приложения.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/features/calendar/ui/location_dialog.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';

import '../../helpers/in_memory_notes.dart';

void main() {
  useInMemoryNotes();

  Future<void> launch(WidgetTester tester) async {
    // Высокое окно: строка сегодняшнего дня (до 31-го) должна попасть
    // в ленивый список, иначе тест зависит от даты запуска.
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Календарь'));
    await tester.pumpAndSettle();
  }

  testWidgets('location picked in the calendar survives a restart', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'notes_json': jsonEncode([
        {'text': 'Утро', 'createdAt': DateTime.now().toIso8601String()},
      ]),
    });
    await launch(tester);

    final now = DateTime.now();
    await tester.tap(find.descendant(
      of: find.byKey(ValueKey('day_${now.year}-${now.month}-${now.day}')),
      matching: find.text('Нет локации'),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(LocationDialog),
        matching: find.byType(TextField),
      ),
      'Мюнхен, Германия',
    );
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Мюнхен, Германия'), findsOneWidget);

    // Текст записи не меняется: локация — факт «указано вами».
    final saved =
        await tester.runAsync(() => NotesRepository.instance.loadAll());
    expect(saved!.single.text, 'Утро');

    // Перезапуск: записи и факты читаются из базы заново.
    await tester.pumpWidget(const SizedBox());
    await launch(tester);
    expect(find.text('Мюнхен, Германия'), findsOneWidget);

    // Повторный выбор показывает, откуда текущая локация.
    await tester.tap(find.text('Мюнхен, Германия'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('fact_provenance')), findsOneWidget);
    expect(
      find.textContaining('Указано вами ·'),
      findsOneWidget,
    );
  });
}
