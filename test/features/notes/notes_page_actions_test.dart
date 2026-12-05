import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';

import '../../helpers/in_memory_notes.dart';

void main() {
  useInMemoryNotes();

  testWidgets('long press on a note offers Copy and copies its text',
      (WidgetTester tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'notes_json': jsonEncode([
        {'text': 'Первая запись', 'createdAt': now.toIso8601String()},
        {
          'text': 'Вторая запись',
          'createdAt': now.subtract(const Duration(minutes: 5)).toIso8601String(),
        },
      ]),
    });

    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );

    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    final note = find.text('Вторая запись');
    if (note.evaluate().isEmpty) {
      // Day may start collapsed: expand it.
      await tester.tap(find.byIcon(Icons.expand_more).first);
      await tester.pumpAndSettle();
    }

    await tester.longPress(find.text('Вторая запись'));
    await tester.pumpAndSettle();

    expect(find.text('Копировать'), findsOneWidget);
    await tester.tap(find.text('Копировать'));
    await tester.pumpAndSettle();

    expect(clipboard, 'Вторая запись');
    expect(find.text('Запись скопирована'), findsOneWidget);
  });

  testWidgets('day info button shows the number of notes for that day',
      (WidgetTester tester) async {
    final today = DateTime.now();
    final noon = DateTime(today.year, today.month, today.day, 12);
    final yesterday = noon.subtract(const Duration(days: 1));
    SharedPreferences.setMockInitialValues({
      'welcome_shown': true,
      'notes_json': jsonEncode([
        {'text': 'A', 'createdAt': noon.toIso8601String()},
        {
          'text': 'B',
          'createdAt': noon.subtract(const Duration(hours: 1)).toIso8601String(),
        },
        {'text': 'C', 'createdAt': yesterday.toIso8601String()},
      ]),
    });

    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();

    // Days are sorted newest first: the first info button is today.
    await tester.tap(find.byIcon(Icons.info_outline).first);
    await tester.pumpAndSettle();
    expect(find.text('Записей: 2'), findsOneWidget);
    await tester.tap(find.text('Закрыть'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.info_outline).at(1));
    await tester.pumpAndSettle();
    expect(find.text('Записей: 1'), findsOneWidget);
  });
}
