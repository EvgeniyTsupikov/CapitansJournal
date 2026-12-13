// lib/features/notes/data/journal_database_opener.dart
//
// Открытие файла базы приложения: сначала [DatabaseEncryption.prepare]
// приводит файл к виду, выбранному в настройках («Шифровать данные»), затем
// база открывается с ключом (или без него). Любая ошибка выше — база
// недоступна, и приложение работает в запасном режиме (см. NotesRepository);
// сам файл при этом не меняется и не пересоздаётся.

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;
import 'package:sqlite3/sqlite3.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/core/storage/db_key_store.dart';
import 'package:flutter_test_logger/features/notes/data/database_encryption.dart';

const String _databaseName = 'capitans_journal';

/// Выполнится в фоновом изоляте сразу после открытия файла: ключ — первым.
void Function(CommonDatabase)? _keySetup(String? keyHex) {
  if (keyHex == null) return null;
  final pragma = DatabaseEncryption.keyPragma(keyHex);
  return (db) => db.execute(pragma);
}

QueryExecutor openJournalExecutor({
  DbKeyStore keys = const SecureDbKeyStore(),
}) => LazyDatabase(() async {
  final prefs = await SharedPreferences.getInstance();
  final wantEncrypted = prefs.getBool(DatabaseEncryption.enabledKey) ?? false;
  final directory = await getApplicationDocumentsDirectory();
  final path = '${directory.path}/$_databaseName.sqlite';
  // Как и drift_flutter: временные файлы SQLite — в доступную папку.
  sqlite3.tempDirectory = (await getTemporaryDirectory()).path;

  final key = await DatabaseEncryption.prepare(
    path: path,
    encrypt: wantEncrypted,
    keys: keys,
  );
  DatabaseEncryption.active = key != null;
  await prefs.setBool(DatabaseEncryption.activeKey, key != null);
  if (wantEncrypted != (key != null)) {
    DebugLog.instance.error('Шифрование базы: нужное состояние не достигнуто');
  }
  return driftDatabase(
    name: _databaseName,
    native: DriftNativeOptions(
      databasePath: () async => path,
      setup: _keySetup(key),
    ),
  );
});
