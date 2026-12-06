// test/features/security/app_lock_store_test.dart
//
// ПИН-код: PBKDF2 по эталонным значениям, хеш вместо ПИН-кода, паузы
// после неверных попыток (переживают перезапуск), код восстановления,
// выключение; настройки блокировки не попадают в резервную копию и не
// восстанавливаются из неё.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/export/data/backup_data.dart';
import 'package:flutter_test_logger/features/export/data/backup_restore.dart';
import 'package:flutter_test_logger/features/security/data/app_lock_store.dart';
import 'package:flutter_test_logger/features/security/data/pin_hash.dart';

import '../../helpers/in_memory_notes.dart';

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

void main() {
  useInMemoryNotes();

  late DateTime now;
  late AppLockStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppLockStore.iterations = 10;
    now = DateTime(2026, 12, 6, 12);
    store = AppLockStore(clock: () => now);
  });

  test('PBKDF2-HMAC-SHA256 matches reference values', () {
    final password = utf8.encode('password');
    final salt = utf8.encode('salt');
    expect(
      _hex(pbkdf2(password, salt, 1, 32)),
      '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
    );
    expect(
      _hex(pbkdf2(password, salt, 2, 32)),
      'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
    );
    expect(
      _hex(pbkdf2(password, salt, 4096, 32)),
      'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a',
    );
  });

  test('a hash checks the PIN and never contains it', () {
    final stored = hashSecret('2468', iterations: 10);
    expect(stored, isNot(contains('2468')));
    expect(stored, startsWith(r'pbkdf2$10$'));
    expect(verifySecret('2468', stored), isTrue);
    expect(verifySecret('2469', stored), isFalse);
    // Каждый раз новая соль.
    expect(hashSecret('2468', iterations: 10), isNot(stored));
    expect(verifySecret('2468', 'испорчено'), isFalse);
    expect(verifySecret('2468', r'pbkdf2$10$!!$!!'), isFalse);
    expect(verifySecret('2468', null), isFalse);
  });

  test('recovery code is readable and typed in any form', () {
    final code = newRecoveryCode();
    expect(code, matches(RegExp(r'^[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$')));
    expect(code, isNot(matches(RegExp('[01OIL]'))));
    expect(normalizeRecoveryCode(' abcd efgh-jkmn '), 'ABCDEFGHJKMN');
  });

  test('wrong PINs pause input, and the pause survives a restart', () async {
    expect(await store.isEnabled(), isFalse);
    final code = await store.setPin('1234', newRecovery: true);
    expect(code, isNotNull);
    expect(await store.isEnabled(), isTrue);
    expect(await store.pinLength(), 4);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getKeys().map(prefs.get).map((v) => '$v'),
      isNot(contains(contains('1234'))),
    );

    expect(await store.checkPin('1234'), isA<PinAccepted>());
    for (var left = freePinAttempts - 1; left > 0; left--) {
      final r = await store.checkPin('0000');
      expect((r as PinRejected).attemptsLeft, left);
      expect(r.blockedUntil, isNull);
    }
    final last = await store.checkPin('0000') as PinRejected;
    expect(last.attemptsLeft, 0);
    expect(last.blockedUntil, now.add(const Duration(seconds: 30)));

    // Пока пауза — даже верный ПИН не проверяется; новый экземпляр
    // (перезапуск) помнит паузу.
    final restarted = AppLockStore(clock: () => now);
    expect(await restarted.checkPin('1234'), isA<PinBlocked>());

    // Пауза прошла: следующая ошибка — пауза длиннее.
    now = now.add(const Duration(seconds: 31));
    final again = await restarted.checkPin('0000') as PinRejected;
    expect(again.blockedUntil, now.add(const Duration(minutes: 1)));

    // Верный ПИН после паузы сбрасывает счётчик.
    now = now.add(const Duration(minutes: 2));
    expect(await restarted.checkPin('1234'), isA<PinAccepted>());
    final fresh = await restarted.checkPin('0000') as PinRejected;
    expect(fresh.attemptsLeft, freePinAttempts - 1);
  });

  test('recovery code opens the way to a new PIN', () async {
    final code = (await store.setPin('1234', newRecovery: true))!;
    expect(await store.checkRecoveryCode('AAAA-AAAA-AAAA'), isA<PinRejected>());
    expect(
      await store.checkRecoveryCode(code.toLowerCase().replaceAll('-', ' ')),
      isA<PinAccepted>(),
    );
    // Смена ПИН-кода оставляет прежний код восстановления.
    expect(await store.setPin('987654'), isNull);
    expect(await store.pinLength(), 6);
    expect(await store.checkRecoveryCode(code), isA<PinAccepted>());
    expect(await store.checkPin('1234'), isA<PinRejected>());
    expect(await store.checkPin('987654'), isA<PinAccepted>());
    // Новый код — старый больше не подходит.
    final next = await store.createRecoveryCode();
    expect(await store.checkRecoveryCode(code), isA<PinRejected>());
    expect(await store.checkRecoveryCode(next), isA<PinAccepted>());

    await store.disable();
    expect(await store.isEnabled(), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getKeys().where((k) => k.startsWith(appLockKeyPrefix)),
      isEmpty,
    );
  });

  test('lock settings stay out of backups and restores', () async {
    await store.setPin('1234', newRecovery: true);
    await store.setTimeoutSeconds(300);
    final backup = await collectBackup(const []);
    expect(backup.keys.where((k) => k.startsWith(appLockKeyPrefix)), isEmpty);

    final old = BackupContents(
      data: {
        'isDarkTheme': true,
        'app_lock_pin': hashSecret('0000', iterations: 10),
        'app_lock_pin_length': 4,
      },
    );
    expect(old.settings.keys, ['isDarkTheme']);
  });
}
