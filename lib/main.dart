// main.dart
import 'dart:io' show Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'debug/debug_log.dart';
import 'pages/notes_page.dart';
import 'route_observer.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _setUpDebugLog();
  final prefs = await SharedPreferences.getInstance();
  // По умолчанию — тёмная тема; выбор пользователя сохраняется.
  final isDark = prefs.getBool('isDarkTheme') ?? true;
  final languageCode = prefs.getString('languageCode') ?? 'ru';
  runApp(MyApp(
    initialDark: isDark,
    initialLocale: Locale(languageCode),
  ));
}

/// Ошибки приложения попадают в журнал отладки (Настройки → «Для
/// разработчиков»), стандартная обработка Flutter при этом сохраняется.
void _setUpDebugLog() {
  final log = DebugLog.instance;
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    log.error('Flutter', details.exception, details.stack);
    previous?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    log.error('Необработанная ошибка', error, stack);
    return true;
  };
  PackageInfo.fromPlatform().then((info) {
    log.info('Запуск: версия ${info.version}+${info.buildNumber} '
        '(${info.packageName}), '
        '${kReleaseMode ? 'release' : kProfileMode ? 'profile' : 'debug'}, '
        '${Platform.operatingSystem} ${Platform.operatingSystemVersion}');
  }).catchError((Object e) {
    log.info('Запуск (версия неизвестна: $e)');
  });
}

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
      title: 'Notes Demo',
      navigatorObservers: [routeObserver],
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
