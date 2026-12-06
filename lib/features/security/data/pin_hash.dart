// lib/features/security/data/pin_hash.dart
//
// Хеш ПИН-кода и кода восстановления: PBKDF2-HMAC-SHA256 со случайной
// солью. Сам ПИН нигде не хранится — только соль и хеш в виде
// `pbkdf2$итерации$соль$хеш` (base64).
// Код восстановления — 12 символов без похожих друг на друга (0/O, 1/I),
// показывается один раз при включении блокировки.

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Итераций PBKDF2 для новых хешей.
const int pinHashIterations = 20000;

/// Хеш [secret] со случайной солью.
String hashSecret(String secret, {int iterations = pinHashIterations}) {
  final salt = randomBytes(16);
  final hash = pbkdf2(utf8.encode(secret), salt, iterations, 32);
  return 'pbkdf2\$$iterations\$${base64.encode(salt)}\$${base64.encode(hash)}';
}

/// Совпадает ли [secret] с сохранённым [stored]. Испорченная строка —
/// не совпадает.
bool verifySecret(String secret, String? stored) {
  if (stored == null) return false;
  final parts = stored.split(r'$');
  if (parts.length != 4 || parts[0] != 'pbkdf2') return false;
  final iterations = int.tryParse(parts[1]);
  if (iterations == null || iterations < 1) return false;
  final Uint8List salt;
  final Uint8List expected;
  try {
    salt = base64.decode(parts[2]);
    expected = base64.decode(parts[3]);
  } on FormatException {
    return false;
  }
  final actual = pbkdf2(
    utf8.encode(secret),
    salt,
    iterations,
    expected.length,
  );
  // Сравнение без раннего выхода.
  var diff = actual.length ^ expected.length;
  for (var i = 0; i < actual.length && i < expected.length; i++) {
    diff |= actual[i] ^ expected[i];
  }
  return diff == 0;
}

/// PBKDF2-HMAC-SHA256 (RFC 8018).
Uint8List pbkdf2(List<int> password, List<int> salt, int iterations, int length) {
  final hmac = Hmac(sha256, password);
  final out = BytesBuilder(copy: false);
  for (var block = 1; out.length < length; block++) {
    final first = Uint8List.fromList([
      ...salt,
      block >> 24 & 0xff,
      block >> 16 & 0xff,
      block >> 8 & 0xff,
      block & 0xff,
    ]);
    var u = Uint8List.fromList(hmac.convert(first).bytes);
    final t = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = Uint8List.fromList(hmac.convert(u).bytes);
      for (var j = 0; j < t.length; j++) {
        t[j] ^= u[j];
      }
    }
    out.add(t);
  }
  return Uint8List.sublistView(out.takeBytes(), 0, length);
}

Uint8List randomBytes(int length) {
  final random = Random.secure();
  return Uint8List.fromList([
    for (var i = 0; i < length; i++) random.nextInt(256),
  ]);
}

/// Символы кода восстановления: без 0/O, 1/I/L, чтобы не путать.
const String _recoveryAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

/// Новый код восстановления вида `ABCD-EFGH-JKMN`.
String newRecoveryCode() {
  final random = Random.secure();
  final chars = [
    for (var i = 0; i < 12; i++)
      _recoveryAlphabet[random.nextInt(_recoveryAlphabet.length)],
  ].join();
  return '${chars.substring(0, 4)}-${chars.substring(4, 8)}-'
      '${chars.substring(8)}';
}

/// Код в том виде, в каком он хешируется: заглавные буквы, без пробелов
/// и дефисов — чтобы «abcd efgh jkmn» тоже подходил.
String normalizeRecoveryCode(String input) =>
    input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
