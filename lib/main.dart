// lib/main.dart
//
// Точка входа: журнал ошибок, начальные тема и язык, блокировка,
// запуск приложения.

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/app/app.dart';
import 'package:flutter_test_logger/core/debug/error_hooks.dart';
import 'package:flutter_test_logger/core/storage/records_database.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/security/data/app_lock.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setUpDebugLog();
  // Корзина, журнал, квесты, команды и шаблоны хранятся в той же базе,
  // что и записи.
  RecordsDatabase.provider = () => NotesRepository.instance.recordsDatabase();
  final prefs = await SharedPreferences.getInstance();
  // По умолчанию — тёмная тема; выбор пользователя сохраняется.
  final isDark = prefs.getBool('isDarkTheme') ?? true;
  final languageCode = prefs.getString('languageCode') ?? 'ru';
  // Блокировка ПИН-кодом: если включена, приложение откроется с экраном
  // блокировки.
  await AppLock.instance.load();
  runApp(MyApp(
    initialDark: isDark,
    initialLocale: Locale(languageCode),
  ));
}
