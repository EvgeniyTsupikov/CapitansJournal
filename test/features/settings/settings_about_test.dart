import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';
import 'package:flutter_test_logger/features/developers/ui/debug_log_page.dart';
import 'package:flutter_test_logger/features/export/ui/export_page.dart';
import 'package:flutter_test_logger/features/settings/ui/settings_page.dart';

import '../../helpers/in_memory_notes.dart';

void main() {
  useInMemoryNotes();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: "CapitansJournal",
      packageName: 'io.github.evgeniytsupikov.captainsjournal',
      version: '1.2.3',
      buildNumber: '7',
      buildSignature: '',
    );
  });

  testWidgets('About dialog shows description, version and links', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ru'), Locale('en')],
        home: SettingsPage(isDarkTheme: false, onThemeChanged: (_) {}),
      ),
    );
    await tester.pumpAndSettle();

    // Version from the build is shown in the settings list.
    final aboutTile = find.text('Версия 1.2.3');
    await tester.scrollUntilVisible(aboutTile, 200);
    await tester.ensureVisible(aboutTile);
    await tester.pumpAndSettle();
    await tester.tap(aboutTile);
    await tester.pumpAndSettle();

    expect(find.textContaining('открытым исходным кодом'), findsOneWidget);
    expect(find.text('Версия 1.2.3'), findsNWidgets(2));
    expect(find.text('Исходный код на GitHub'), findsOneWidget);
    expect(find.text('Open source, лицензия GNU AGPL-3.0'), findsOneWidget);
    expect(find.text('Created by Evgeniy Tsupikov'), findsOneWidget);
    expect(find.text('https://evgeniy-tsupikov.com/'), findsOneWidget);
  });

  testWidgets('developers section expands and opens the debug log', (
    WidgetTester tester,
  ) async {
    DebugLog.instance = DebugLog(openFile: () async => null)
      ..info('Запуск: тест');
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ru'), Locale('en')],
        home: SettingsPage(isDarkTheme: false, onThemeChanged: (_) {}),
      ),
    );
    await tester.pumpAndSettle();

    final section = find.text('Для разработчиков');
    await tester.scrollUntilVisible(section, 200);
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    // Collapsed until tapped.
    expect(find.text('Журнал отладки'), findsNothing);
    await tester.tap(section);
    await tester.pumpAndSettle();

    final debugLog = find.text('Журнал отладки');
    await tester.scrollUntilVisible(debugLog, 200);
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(debugLog);
    await tester.pumpAndSettle();

    expect(find.byType(DebugLogPage), findsOneWidget);
    expect(find.textContaining('Запуск: тест'), findsOneWidget);
  });

  testWidgets('export lives in its own settings menu', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ru'), Locale('en')],
        home: SettingsPage(isDarkTheme: false, onThemeChanged: (_) {}),
      ),
    );
    await tester.pumpAndSettle();

    // The export action itself is not on the main settings screen.
    expect(find.text('Сохранить ZIP на устройстве'), findsNothing);

    final menu = find.text('Импорт и экспорт');
    await tester.scrollUntilVisible(menu, 200);
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();

    expect(find.byType(ExportPage), findsOneWidget);
    expect(find.text('Сохранить ZIP на устройстве'), findsOneWidget);
  });
}
