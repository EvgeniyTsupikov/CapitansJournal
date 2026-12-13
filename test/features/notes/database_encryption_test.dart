// test/features/notes/database_encryption_test.dart
//
// Шифрование файла базы (SQLCipher): обычная → зашифрованная и обратно с
// сохранением данных и user_version; открытый текст не остаётся в файле;
// потерянный ключ — ошибка, файл не тронут; временные файлы убираются.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:flutter_test_logger/core/storage/db_key_store.dart';
import 'package:flutter_test_logger/features/notes/data/database_encryption.dart';

const _secret = 'секретная запись про магний';

void _seed(String path, {String? key}) {
  final db = sqlite3.open(path);
  if (key != null) db.execute(DatabaseEncryption.keyPragma(key));
  db.execute('CREATE TABLE active_notes (id TEXT, text TEXT)');
  db.execute('CREATE TABLE records (collection TEXT, json TEXT)');
  for (var i = 0; i < 50; i++) {
    db.execute('INSERT INTO active_notes VALUES (?, ?)', [
      'n$i',
      '$_secret $i',
    ]);
  }
  db.execute(
    "INSERT INTO records VALUES ('quests', '{\"title\":\"$_secret\"}')",
  );
  db.execute('PRAGMA user_version = 4');
  db.close();
}

/// Лежит ли текст записи в файле открытым видом.
bool _fileHasText(String path) => utf8
    .decode(File(path).readAsBytesSync(), allowMalformed: true)
    .contains('секретная');

void main() {
  late Directory dir;
  late String path;
  late MemoryDbKeyStore keys;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('enc');
    path = '${dir.path}/journal.sqlite';
    keys = MemoryDbKeyStore();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('нет файла: создаётся сразу в нужном виде, ключ выдаётся', () async {
    expect(
      await DatabaseEncryption.prepare(path: path, encrypt: false, keys: keys),
      isNull,
    );
    expect(keys.key, isNull);
    final key = await DatabaseEncryption.prepare(
      path: path,
      encrypt: true,
      keys: keys,
    );
    expect(key, keys.key);
    expect(key, hasLength(64));
  });

  test('обычная → зашифрованная → обычная: данные и версия целы', () async {
    _seed(path);
    expect(_fileHasText(path), isTrue);

    final key = await DatabaseEncryption.prepare(
      path: path,
      encrypt: true,
      keys: keys,
    );
    expect(key, isNotNull);
    expect(_fileHasText(path), isFalse);
    expect(DatabaseEncryption.inspect(path, key), DatabaseFileState.encrypted);
    // Без ключа файл — не база; с ключом — все данные.
    expect(() => DatabaseEncryption.inspect(path, null), throwsA(anything));
    var db = sqlite3.open(path)..execute(DatabaseEncryption.keyPragma(key!));
    expect(db.select('SELECT count(*) c FROM active_notes').first['c'], 50);
    expect(
      db.select('SELECT json FROM records').first['json'],
      contains(_secret),
    );
    expect(db.select('PRAGMA user_version').first.values.first, 4);
    db.close();
    // Повторное включение ничего не меняет.
    expect(
      await DatabaseEncryption.prepare(path: path, encrypt: true, keys: keys),
      key,
    );
    // Рядом не остаётся ни прежнего файла, ни временных.
    expect(dir.listSync().map((e) => e.path.split('/').last), [
      'journal.sqlite',
    ]);

    // Обратно.
    expect(
      await DatabaseEncryption.prepare(path: path, encrypt: false, keys: keys),
      isNull,
    );
    expect(_fileHasText(path), isTrue);
    db = sqlite3.open(path);
    expect(db.select('SELECT count(*) c FROM active_notes').first['c'], 50);
    expect(db.select('PRAGMA user_version').first.values.first, 4);
    db.close();
    expect(dir.listSync().map((e) => e.path.split('/').last), [
      'journal.sqlite',
    ]);
  });

  test('ключ потерян: ошибка, файл не тронут, новый ключ не выдан', () async {
    _seed(path, key: 'ab' * 32);
    final before = File(path).readAsBytesSync();
    await expectLater(
      DatabaseEncryption.prepare(path: path, encrypt: true, keys: keys),
      throwsA(isA<DatabaseEncryptionException>()),
    );
    expect(keys.key, isNull);
    expect(File(path).readAsBytesSync(), before);
  });

  test('чужой ключ в Keystore: тоже ошибка без изменений', () async {
    _seed(path, key: 'ab' * 32);
    keys.key = 'cd' * 32;
    final before = File(path).readAsBytesSync();
    await expectLater(
      DatabaseEncryption.prepare(path: path, encrypt: false, keys: keys),
      throwsA(isA<DatabaseEncryptionException>()),
    );
    expect(File(path).readAsBytesSync(), before);
  });
}
