// lib/app/app.dart
//
// Корневой виджет: MaterialApp, тема, язык, переводы, наблюдатель навигации.
// Выбор темы и языка сохраняется в настройках.

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/system_bars_inset.dart';
import 'package:flutter_test_logger/app/route_observer.dart';
import 'package:flutter_test_logger/features/notes/ui/notes_page.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class MyApp extends StatefulWidget {
  final bool initialDark;
  final Locale initialLocale;
  const MyApp({
    super.key,
    required this.initialDark,
    required this.initialLocale,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDark;
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _isDark = widget.initialDark;
    _locale = widget.initialLocale;
    Intl.defaultLocale = _locale.languageCode;
  }

  void _toggleTheme(bool dark) async {
    setState(() => _isDark = dark);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkTheme', dark);
  }

  void _changeLanguage(Locale locale) async {
    setState(() {
      _locale = locale;
      Intl.defaultLocale = locale.languageCode;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CapitansJournal',
      navigatorObservers: [routeObserver],
      // Ни один экран не уходит под системную панель навигации.
      builder: (context, child) =>
          SystemBarsInset(child: child ?? const SizedBox.shrink()),
      theme: _isDark ? ThemeData.dark() : ThemeData.light(),
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ru', ''),
        Locale('en', ''),
        Locale('uk', ''),
        Locale('de', ''),
      ],
      home: NotesPage(
        onThemeChanged: _toggleTheme,
        onLanguageChanged: _changeLanguage,
        currentLocale: _locale,
      ),
    );
  }
}
