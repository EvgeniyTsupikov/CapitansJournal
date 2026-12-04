// lib/main.dart
//
// Точка входа: журнал ошибок, начальные тема и язык, запуск приложения.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/core/debug/error_hooks.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setUpDebugLog();
  final prefs = await SharedPreferences.getInstance();
  // По умолчанию — тёмная тема; выбор пользователя сохраняется.
  final isDark = prefs.getBool('isDarkTheme') ?? true;
  final languageCode = prefs.getString('languageCode') ?? 'ru';
  runApp(MyApp(
    initialDark: isDark,
    initialLocale: Locale(languageCode),
  ));
}
