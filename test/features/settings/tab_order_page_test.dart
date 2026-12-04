// test/features/settings/tab_order_page_test.dart
//
// Экран «Порядок вкладок» читает и сохраняет настройки через TabSettings.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/settings/data/tab_settings.dart';
import 'package:flutter_test_logger/features/settings/ui/tab_order_page.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

Widget _app() => const MaterialApp(
      locale: Locale('en'),
      supportedLocales: [Locale('en'), Locale('ru')],
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: TabOrderSettingsPage(),
    );

void main() {
  testWidgets('показывает сохранённый порядок', (tester) async {
    SharedPreferences.setMockInitialValues({
      TabSettings.orderKey: '["quests","notes","calendar"]',
    });
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final titles = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((t) => (t.title as Text).data)
        .toList();
    expect(titles, ['Quests', 'Notes', 'Calendar']);
  });

  testWidgets('скрытие вкладки по умолчанию переносит выбор на первую видимую',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    // Первый переключатель — «Notes», она же вкладка по умолчанию.
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    final saved = await TabSettings.load();
    expect(saved.visibility['notes'], isFalse);
    expect(saved.defaultTab, 'calendar');
  });
}
