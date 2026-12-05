// lib/features/settings/data/ui_preferences.dart
//
// Простые настройки интерфейса в SharedPreferences.

import 'package:shared_preferences/shared_preferences.dart';

/// Включены ли анимации (по умолчанию — да).
const String animationsEnabledKey = 'animations_enabled';

Future<bool> loadAnimationsEnabled() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(animationsEnabledKey) ?? true;
}

Future<void> saveAnimationsEnabled(bool value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(animationsEnabledKey, value);
}

/// Запоминать вкладку, месяц календаря и место в списках между запусками
/// (по умолчанию — нет: открывается вкладка по умолчанию, списки сверху).
const String rememberPositionKey = 'remember_position';

Future<bool> loadRememberPosition() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(rememberPositionKey) ?? false;
}

Future<void> saveRememberPosition(bool value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(rememberPositionKey, value);
}

/// Показывать версию приложения справа от названия (по умолчанию — да).
const String showVersionInTitleKey = 'show_version_in_title';

Future<bool> loadShowVersionInTitle() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(showVersionInTitleKey) ?? true;
}

Future<void> saveShowVersionInTitle(bool value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(showVersionInTitleKey, value);
}
