import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/main.dart';

void main() {
  testWidgets('long press on a note offers Copy and copies its text',
      (WidgetTester tester) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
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
}
