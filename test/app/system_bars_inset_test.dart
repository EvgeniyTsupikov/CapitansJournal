// test/app/system_bars_inset_test.dart
//
// Низ экранов не уходит под системную панель навигации: на телефоне с
// панелью 48 dp и главный экран, и открытые поверх него экраны
// заканчиваются над панелью, а последний пункт списка прокручивается
// выше неё.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/features/settings/ui/settings_page.dart';

import '../helpers/in_memory_notes.dart';

void main() {
  useInMemoryNotes();

  testWidgets('screens end above the system navigation bar', (tester) async {
    SharedPreferences.setMockInitialValues({'welcome_shown': true});
    const navBar = 48.0;
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1080, 2000);
    tester.view.padding = const FakeViewPadding(bottom: navBar * 3);
    addTearDown(tester.view.reset);
    final visibleBottom = 2000 / 3 - navBar;

    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.byType(Scaffold).first).dy, visibleBottom);

    // Экран, открытый поверх: его последний пункт виден целиком.
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    final settings = find.descendant(
      of: find.byType(SettingsPage),
      matching: find.byType(Scaffold),
    );
    expect(tester.getBottomLeft(settings).dy, visibleBottom);
    final last = find.text('For developers');
    await tester.scrollUntilVisible(
      last,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(last).dy, lessThanOrEqualTo(visibleBottom));
  });
}
