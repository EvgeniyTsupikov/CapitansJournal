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
