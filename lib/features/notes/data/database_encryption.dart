// lib/features/notes/data/database_encryption.dart
//
// Шифрование файла базы (SQLCipher). Включается в настройках («Шифровать
// данные») и применяется при следующем запуске, до открытия базы:
//   - файла нет — создаётся сразу в нужном виде;
//   - обычная база → зашифрованная (и обратно): `sqlcipher_export` во
//     временный файл, сверка числа строк в каждой таблице, замена файла,
//     повторная сверка уже по новому файлу; прежний файл стирается только
//     после этого. Любая ошибка — прежняя база остаётся на месте;
//   - файл не открывается ни с ключом, ни без него (ключ потерян) — ошибка:
//     файл не трогаем и новый на его месте не создаём.
// Ключ — 64 шестнадцатеричных знака в Android Keystore ([DbKeyStore]).

import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import 'package:flutter_test_logger/core/storage/db_key_store.dart';

/// Состояние файла базы.
enum DatabaseFileState { missing, plain, encrypted }

class DatabaseEncryptionException implements Exception {
  const DatabaseEncryptionException(this.message);
  final String message;
  @override
  String toString() => 'DatabaseEncryptionException: $message';
}

class DatabaseEncryption {
  /// Настройка «Шифровать данные» (SharedPreferences).
  static const String enabledKey = 'db_encryption_enabled';

  /// Каким файл стал на самом деле при последнем запуске (для экрана).
  static const String activeKey = 'db_encryption_active';

  /// true — база этого запуска зашифрована; от этого зависит, стирать ли
  /// старые открытые копии списков в настройках.
  static bool active = false;

  /// Сам PRAGMA ключа: шестнадцатеричный ключ SQLCipher, без «соли» из
  /// пароля.
  static String keyPragma(String keyHex) => 'PRAGMA key = "x\'$keyHex\'"';

  static Database _open(String path, String? keyHex, {bool readOnly = false}) {
    final db = sqlite3.open(
      path,
      mode: readOnly ? OpenMode.readOnly : OpenMode.readWriteCreate,
    );
    if (keyHex != null) db.execute(keyPragma(keyHex));
    return db;
  }

  /// Читается ли файл с этим ключом (null — без ключа).
  static bool _opens(String path, String? keyHex) {
    Database? db;
    try {
      db = _open(path, keyHex, readOnly: true);
      db.select('SELECT count(*) FROM sqlite_master');
      return true;
    } on SqliteException {
      return false;
    } finally {
      db?.close();
    }
  }

  /// Какая база лежит по [path].
  static DatabaseFileState inspect(String path, String? keyHex) {
    final file = File(path);
    if (!file.existsSync() || file.lengthSync() == 0) {
      return DatabaseFileState.missing;
    }
    if (_opens(path, null)) return DatabaseFileState.plain;
    if (keyHex != null && _opens(path, keyHex)) {
      return DatabaseFileState.encrypted;
    }
    throw const DatabaseEncryptionException(
      'База не открывается: ни без ключа, ни с ключом из Keystore',
    );
  }

  /// Приводит файл базы к нужному виду и возвращает ключ для открытия
  /// (null — база обычная).
  static Future<String?> prepare({
    required String path,
    required bool encrypt,
    required DbKeyStore keys,
  }) async {
    final stored = await keys.read();
    final state = inspect(path, stored);
    switch (state) {
      case DatabaseFileState.missing:
        return encrypt ? (stored ?? await keys.create()) : null;
      case DatabaseFileState.plain:
        if (!encrypt) return null;
        final key = stored ?? await keys.create();
        _convert(path, from: null, to: key);
        return key;
      case DatabaseFileState.encrypted:
        if (encrypt) return stored;
        _convert(path, from: stored, to: null);
        return null;
    }
  }

  static String _quote(String name) => '"${name.replaceAll('"', '""')}"';

  static Map<String, int> _counts(Database db, String schema) {
    final tables = db
        .select(
          "SELECT name FROM $schema.sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%' ORDER BY name",
        )
        .map((r) => r['name'] as String)
        .toList();
    return {
      for (final t in tables)
        t: db.select('SELECT count(*) AS c FROM $schema.${_quote(t)}').first['c']
            as int,
    };
  }

  static bool _sameCounts(Map<String, int> a, Map<String, int> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  static void _deleteSidecars(String path) {
    for (final suffix in ['-wal', '-shm', '-journal']) {
      final f = File('$path$suffix');
      if (f.existsSync()) f.deleteSync();
    }
  }

  /// Затирает файл нулями и удаляет (на флеш-памяти это лишь попытка).
  static void _wipe(String path) {
    final f = File(path);
    if (!f.existsSync()) return;
    try {
      final length = f.lengthSync();
      final raf = f.openSync(mode: FileMode.write);
      const chunk = 64 * 1024;
      final zeros = List<int>.filled(chunk, 0);
      for (var written = 0; written < length; written += chunk) {
        raf.writeFromSync(zeros, 0, (length - written).clamp(0, chunk));
      }
      raf.flushSync();
      raf.closeSync();
    } on FileSystemException {
      // Не вышло затереть — всё равно удаляем.
    }
    f.deleteSync();
  }

  /// Переписывает базу из ключа [from] в ключ [to] (null — без шифрования).
  static void _convert(String path, {String? from, String? to}) {
    final tmp = '$path.converting';
    final bak = '$path.before-convert';
    _wipe(tmp);
    _wipe(bak);
    _deleteSidecars(tmp);

    Map<String, int> before;
    final db = _open(path, from);
    try {
      // Хвост журнала (WAL) — в основной файл, иначе его потеряем.
      db.select('PRAGMA wal_checkpoint(TRUNCATE)');
      final version = db.select('PRAGMA user_version').first.values.first;
      final targetKey = to == null ? "''" : '"x\'$to\'"';
      db.execute("ATTACH DATABASE '${tmp.replaceAll("'", "''")}' "
          'AS target KEY $targetKey');
      db.select("SELECT sqlcipher_export('target')");
      db.execute('PRAGMA target.user_version = $version');
      before = _counts(db, 'main');
      final copied = _counts(db, 'target');
      db.execute('DETACH DATABASE target');
      if (!_sameCounts(before, copied)) {
        throw const DatabaseEncryptionException(
          'Число строк после копирования не совпало',
        );
      }
    } catch (_) {
      db.close();
      _wipe(tmp);
      _deleteSidecars(tmp);
      rethrow;
    }
    db.close();

    File(path).renameSync(bak);
    _deleteSidecars(path);
    File(tmp).renameSync(path);
    _deleteSidecars(tmp);

    // Проверка уже по новому файлу; не сошлось — возвращаем прежний.
    try {
      final check = _open(path, to);
      try {
        if (!_sameCounts(before, _counts(check, 'main'))) {
          throw const DatabaseEncryptionException(
            'Новый файл базы не совпал с прежним',
          );
        }
      } finally {
        check.close();
      }
    } catch (_) {
      _deleteSidecars(path);
      File(path).deleteSync();
      File(bak).renameSync(path);
      rethrow;
    }
    _wipe(bak);
  }
}
