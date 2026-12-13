// lib/core/storage/db_key_store.dart
//
// Ключ шифрования базы. Лежит в защищённом хранилище Android (Keystore:
// RSA + AES-GCM, ключ не покидает аппаратное хранилище телефона), а не
// в настройках приложения. Ключ случайный — 32 байта, не из PIN: поэтому
// забытый PIN не делает данные нечитаемыми.

import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class DbKeyStore {
  /// Ключ как 64 шестнадцатеричных знака; null — ключа ещё нет.
  Future<String?> read();

  /// Создаёт и сохраняет новый ключ. Вызывать, только если ключа нет и
  /// зашифрованной базы тоже: иначе прежняя база станет нечитаемой.
  Future<String> create();
}

class SecureDbKeyStore implements DbKeyStore {
  /// [name] — имя записи в защищённом хранилище: у базы и у фото ключи разные.
  const SecureDbKeyStore({this.name = 'journal_db_key'});

  final String name;
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  @override
  Future<String?> read() async {
    final value = await _storage.read(key: name);
    return value != null && RegExp(r'^[0-9a-f]{64}$').hasMatch(value)
        ? value
        : null;
  }

  @override
  Future<String> create() async {
    final random = Random.secure();
    final key = [
      for (var i = 0; i < 32; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    await _storage.write(key: name, value: key);
    // Убеждаемся, что ключ действительно записался, до шифрования базы.
    if (await read() != key) {
      throw StateError('Ключ шифрования не сохранился');
    }
    return key;
  }
}

/// Ключ в памяти — для тестов.
class MemoryDbKeyStore implements DbKeyStore {
  MemoryDbKeyStore([this.key]);

  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<String> create() async => key = '00112233445566778899aabbccddeeff' * 2;
}
