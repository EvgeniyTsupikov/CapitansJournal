// test/features/calendar/calendar_location_save_test.dart
//
// Локация, выбранная в календаре, сохраняется в записи и переживает
// перезапуск приложения.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/features/calendar/ui/location_dialog.dart';

import '../../helpers/in_memory_notes.dart';

void main() {
  useInMemoryNotes();

  Future<void> launch(WidgetTester tester) async {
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

    // Перезапуск: записи читаются из базы заново.
    await tester.pumpWidget(const SizedBox());
    await launch(tester);
    expect(find.text('Мюнхен, Германия'), findsOneWidget);
  });
}
