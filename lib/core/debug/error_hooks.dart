// lib/core/debug/error_hooks.dart
//
// Подключает журнал отладки к ошибкам Flutter и платформы и пишет строку
// о запуске. Вызывается один раз из main().

import 'dart:io' show Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';

/// Ошибки приложения попадают в журнал отладки (Настройки → «Для
/// разработчиков»), стандартная обработка Flutter при этом сохраняется.
void setUpDebugLog() {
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
