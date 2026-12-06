// lib/features/security/data/secure_window.dart
//
// Android-часть блокировки (MainActivity.kt, канал `captainsjournal/security`):
//   - setSecure — FLAG_SECURE: в списке недавних вместо содержимого пустой
//     экран, скриншоты и запись экрана запрещены;
//   - moveToBack — «Назад» на экране блокировки сворачивает приложение.
// Не на Android (и в тестах) вызовы ничего не делают.

import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';

const MethodChannel _channel = MethodChannel('captainsjournal/security');

Future<void> setSecureWindow(bool secure) async {
  if (!Platform.isAndroid) return;
  try {
    await _channel.invokeMethod<void>('setSecure', {'secure': secure});
  } on MissingPluginException {
    // Не Android или тест.
  } catch (error, stack) {
    DebugLog.instance.error('Блокировка: FLAG_SECURE', error, stack);
  }
}

Future<void> moveAppToBack() async {
  if (!Platform.isAndroid) return;
  try {
    await _channel.invokeMethod<void>('moveToBack');
  } on MissingPluginException {
    await SystemNavigator.pop();
  } catch (error, stack) {
    DebugLog.instance.error('Блокировка: свернуть приложение', error, stack);
  }
}
