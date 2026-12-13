// lib/features/security/data/biometric_auth.dart
//
// Вход по отпечатку пальца или лицу (local_auth): есть ли на телефоне
// записанный отпечаток/лицо и системное окно проверки. Только биометрия —
// без перехода на системный ПИН телефона: запасной вариант — ПИН-код
// приложения. Не на Android (тесты) — недоступно; в тестах подменяется.

import 'dart:io' show Platform;

import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';

/// Результат системного окна проверки.
enum BiometricResult {
  /// Отпечаток или лицо подошли.
  success,

  /// Окно закрыли, не подошло или слишком много попыток — вводите ПИН-код.
  failed,

  /// На телефоне нет отпечатка/лица или датчик недоступен.
  unavailable,
}

class BiometricAuth {
  const BiometricAuth();

  /// Можно ли сейчас войти по отпечатку или лицу.
  Future<bool> isAvailable() async {
    if (!Platform.isAndroid) return false;
    try {
      final auth = LocalAuthentication();
      if (!await auth.isDeviceSupported()) return false;
      return (await auth.getAvailableBiometrics()).isNotEmpty;
    } catch (error, stack) {
      DebugLog.instance.error('Биометрия: проверка датчика', error, stack);
      return false;
    }
  }

  /// Системное окно; [reason] — подпись в нём, [title] и [cancel] —
  /// заголовок и кнопка отмены (на языке приложения).
  Future<BiometricResult> authenticate({
    required String reason,
    required String title,
    required String cancel,
  }) async {
    if (!Platform.isAndroid) return BiometricResult.unavailable;
    try {
      final ok = await LocalAuthentication().authenticate(
        localizedReason: reason,
        biometricOnly: true,
        authMessages: [
          AndroidAuthMessages(signInTitle: title, cancelButton: cancel),
        ],
      );
      return ok ? BiometricResult.success : BiometricResult.failed;
    } on LocalAuthException catch (error) {
      DebugLog.instance.info('Биометрия: ${error.code.name}');
      return switch (error.code) {
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable =>
          BiometricResult.unavailable,
        _ => BiometricResult.failed,
      };
    } catch (error, stack) {
      DebugLog.instance.error('Биометрия: окно проверки', error, stack);
      return BiometricResult.failed;
    }
  }
}
