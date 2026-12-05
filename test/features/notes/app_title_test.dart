// test/features/notes/app_title_test.dart
//
// Версия справа от названия: видна по умолчанию, выключается в
// Настройки → Интерфейс, и заголовок сразу это учитывает.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/features/notes/ui/app_title.dart';

import '../../helpers/in_memory_notes.dart';

void main() {
  useInMemoryNotes();

  setUp(() {
    SharedPreferences.setMockInitialValues({'welcome_shown': true});
    PackageInfo.setMockInitialValues(
      appName: 'CapitansJournal',
      packageName: 'io.github.evgeniytsupikov.captainsjournal',
      version: '1.4.0-beta.2',
      buildNumber: '10',
      buildSignature: '',
    );
  });

  String title(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const Key('app_title')))
      .textSpan!
      .toPlainText();

  testWidgets('shows the version and hides it from settings', (tester) async {
    await tester.pumpWidget(
      const MyApp(initialDark: false, initialLocale: Locale('ru')),
    );
    await tester.pumpAndSettle();
    expect(title(tester), 'CapitansJournal  1.4.0-beta.2');

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('show_version_switch')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('app_title')), findsNothing);
    expect(find.text('CapitansJournal'), findsOneWidget);
    expect(find.byType(AppTitle), findsOneWidget);
  });
}
