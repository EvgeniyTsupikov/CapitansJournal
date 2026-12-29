// test/features/settings/tab_order_page_test.dart
//
// Экран «Порядок вкладок» читает и сохраняет настройки через TabSettings.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/settings/data/tab_settings.dart';
import 'package:flutter_test_logger/features/settings/ui/tab_order_page.dart';

import '../../helpers/localized_app.dart';

Widget _app() => localizedApp(const TabOrderSettingsPage());

void main() {
  testWidgets('показывает сохранённый порядок', (tester) async {
    SharedPreferences.setMockInitialValues({
      TabSettings.orderKey: '["quests","notes","calendar"]',
    });
    // Высокий экран: все вкладки помещаются в список.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final titles = tester
        .widgetList<ListTile>(
          find.descendant(
            of: find.byType(ReorderableListView),
            matching: find.byType(ListTile),
          ),
        )
        .map((t) => (t.title as Text).data)
        .toList();
    expect(titles, [
      'Quests',
      'Notes',
      'Calendar',
      'Flow',
      'Archive',
      'Places',
      'Items',
    ]);
  });

  testWidgets('скрытие вкладки по умолчанию переносит выбор на первую видимую',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    // Первый переключатель вкладки — «Notes», она же вкладка по умолчанию.
    await tester.tap(
      find.descendant(
        of: find.byType(ReorderableListView),
        matching: find.byType(Switch),
      ).first,
    );
    await tester.pumpAndSettle();

    final saved = await TabSettings.load();
    expect(saved.visibility['notes'], isFalse);
    expect(saved.defaultTab, 'calendar');
  });

  testWidgets('переключатель «долгое нажатие» сохраняется', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tab_long_press_switch')));
    await tester.pumpAndSettle();

    expect((await TabSettings.load()).longPressReorder, isFalse);
  });
}
