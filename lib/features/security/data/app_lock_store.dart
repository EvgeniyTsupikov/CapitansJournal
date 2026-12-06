// lib/features/security/data/app_lock_store.dart
//
// Настройки блокировки в SharedPreferences (все ключи — `app_lock_…`;
// в резервную копию они не попадают):
//   - хеш ПИН-кода и его длина (ввод проверяется, как только набраны
//     все цифры);
//   - хеш кода восстановления;
//   - через сколько секунд в фоне блокировать;
//   - скрывать ли содержимое в списке недавних и на скриншотах;
//   - входить ли по отпечатку пальца или лицу (по желанию, выключено);
//   - неверные попытки и «ввод заблокирован до» — переживают перезапуск,
//     чтобы подбор нельзя было продолжить, закрыв приложение.

import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/security/data/pin_hash.dart';

/// Префикс всех ключей блокировки.
const String appLockKeyPrefix = 'app_lock_';

const String _pinKey = 'app_lock_pin';
const String _pinLengthKey = 'app_lock_pin_length';
const String _recoveryKey = 'app_lock_recovery';
const String _timeoutKey = 'app_lock_timeout';
const String _hideContentKey = 'app_lock_hide_content';
const String _biometricKey = 'app_lock_biometric';
const String _failuresKey = 'app_lock_failures';
const String _blockedUntilKey = 'app_lock_blocked_until';

/// Длина ПИН-кода.
const int minPinLength = 4;
const int maxPinLength = 6;

/// Варианты «Блокировать через» в секундах; 0 — сразу.
const List<int> lockTimeoutOptions = [0, 60, 300, 900];

/// Неверных попыток без паузы.
const int freePinAttempts = 5;

/// Пауза после [freePinAttempts] неверных попыток, затем после каждой
/// следующей; дальше — последняя.
const List<Duration> pinAttemptDelays = [
  Duration(seconds: 30),
  Duration(minutes: 1),
  Duration(minutes: 5),
  Duration(minutes: 15),
  Duration(minutes: 30),
  Duration(hours: 1),
];

/// Результат проверки ПИН-кода.
sealed class PinCheck {
  const PinCheck();
}

class PinAccepted extends PinCheck {
  const PinAccepted();
}

/// Неверный ПИН. [attemptsLeft] — сколько ещё можно до паузы (0 — пауза
/// уже началась, см. [blockedUntil]).
class PinRejected extends PinCheck {
  const PinRejected({required this.attemptsLeft, this.blockedUntil});
  final int attemptsLeft;
  final DateTime? blockedUntil;
}

/// Ввод на паузе после многих неверных попыток.
class PinBlocked extends PinCheck {
  const PinBlocked(this.until);
  final DateTime until;
}

class AppLockStore {
  AppLockStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Итераций хеша; в тестах меньше, чтобы не ждать.
  static int iterations = pinHashIterations;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> isEnabled() async => (await _prefs).getString(_pinKey) != null;

  Future<int> pinLength() async =>
      (await _prefs).getInt(_pinLengthKey) ?? minPinLength;

  /// Секунд в фоне до блокировки (по умолчанию — сразу).
  Future<int> timeoutSeconds() async => (await _prefs).getInt(_timeoutKey) ?? 0;

  Future<void> setTimeoutSeconds(int seconds) async =>
      (await _prefs).setInt(_timeoutKey, seconds);

  /// Скрывать содержимое в недавних (по умолчанию — да).
  Future<bool> hideContent() async =>
      (await _prefs).getBool(_hideContentKey) ?? true;

  Future<void> setHideContent(bool value) async =>
      (await _prefs).setBool(_hideContentKey, value);

  /// Вход по отпечатку пальца или лицу (по умолчанию — нет).
  Future<bool> biometric() async =>
      (await _prefs).getBool(_biometricKey) ?? false;

  Future<void> setBiometric(bool value) async =>
      (await _prefs).setBool(_biometricKey, value);

  /// Включает блокировку (или меняет ПИН). Возвращает новый код
  /// восстановления, если его ещё не было или [newRecovery] = true;
  /// иначе null — старый код остаётся.
  Future<String?> setPin(String pin, {bool newRecovery = false}) async {
    final prefs = await _prefs;
    await prefs.setString(_pinKey, hashSecret(pin, iterations: iterations));
    await prefs.setInt(_pinLengthKey, pin.length);
    await _resetFailures(prefs);
    if (!newRecovery && prefs.getString(_recoveryKey) != null) return null;
    return createRecoveryCode();
  }

  /// Новый код восстановления; старый перестаёт подходить.
  Future<String> createRecoveryCode() async {
    final code = newRecoveryCode();
    await (await _prefs).setString(
      _recoveryKey,
      hashSecret(normalizeRecoveryCode(code), iterations: iterations),
    );
    return code;
  }

  /// Выключает блокировку: ПИН, код восстановления, попытки.
  Future<void> disable() async {
    final prefs = await _prefs;
    for (final key in [
      _pinKey,
      _pinLengthKey,
      _recoveryKey,
      _biometricKey,
      _failuresKey,
      _blockedUntilKey,
    ]) {
      await prefs.remove(key);
    }
  }

  /// Ввод на паузе до этого времени (или null).
  Future<DateTime?> blockedUntil() async {
    final ms = (await _prefs).getInt(_blockedUntilKey);
    if (ms == null) return null;
    final until = DateTime.fromMillisecondsSinceEpoch(ms);
    return until.isAfter(_clock()) ? until : null;
  }

  Future<PinCheck> checkPin(String pin) async {
    final prefs = await _prefs;
    return _check(prefs, () => verifySecret(pin, prefs.getString(_pinKey)));
  }

  /// Код восстановления; неверный считается неверной попыткой, как ПИН.
  Future<PinCheck> checkRecoveryCode(String code) async {
    final prefs = await _prefs;
    return _check(
      prefs,
      () => verifySecret(
        normalizeRecoveryCode(code),
        prefs.getString(_recoveryKey),
      ),
    );
  }

  Future<PinCheck> _check(SharedPreferences prefs, bool Function() ok) async {
    final blocked = await blockedUntil();
    if (blocked != null) return PinBlocked(blocked);
    if (ok()) {
      await _resetFailures(prefs);
      return const PinAccepted();
    }
    final failures = (prefs.getInt(_failuresKey) ?? 0) + 1;
    await prefs.setInt(_failuresKey, failures);
    if (failures < freePinAttempts) {
      return PinRejected(attemptsLeft: freePinAttempts - failures);
    }
    final step = (failures - freePinAttempts).clamp(
      0,
      pinAttemptDelays.length - 1,
    );
    final until = _clock().add(pinAttemptDelays[step]);
    await prefs.setInt(_blockedUntilKey, until.millisecondsSinceEpoch);
    return PinRejected(attemptsLeft: 0, blockedUntil: until);
  }

  Future<void> _resetFailures(SharedPreferences prefs) async {
    await prefs.remove(_failuresKey);
    await prefs.remove(_blockedUntilKey);
  }
}
