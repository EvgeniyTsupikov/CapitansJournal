// lib/features/export/data/backup_data.dart
//
// Данные для резервной копии: все настройки из SharedPreferences, а поверх
// них — актуальные списки из базы (корзина, журнал, квесты, команды,
// шаблоны) под теми же ключами и в том же формате (JSON-строка списка),
// и факты о днях (`day_facts`, список объектов). Настройки блокировки
// (`app_lock_…`) не копируются.
// Так копия выглядит как раньше, но содержит свежие данные, а не JSON
// на момент переноса в базу.

import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/records_database.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/security/data/app_lock_store.dart';

Future<Map<String, Object?>> collectBackup(List<Note> notes) async {
  final prefs = await SharedPreferences.getInstance();
  final backup = <String, Object?>{
    // ПИН-код (даже хеш) и код восстановления в копию не попадают.
    for (final key in prefs.getKeys())
      if (!key.startsWith(appLockKeyPrefix)) key: prefs.get(key),
  };
  final db = await RecordsDatabase.provider?.call();
  if (db != null) {
    for (final collection in await db.collectionNames()) {
      final rows = await db.readCollection(collection);
      backup[collection] = '[${rows.join(',')}]';
    }
    // Факты о днях (локации с происхождением).
    backup['day_facts'] = await db.readDayFacts();
  }
  // Актуальные записи из базы, в формате старого `notes_json`.
  // (`notes_json` в настройках — копия на момент переноса в базу.)
  backup['active_notes'] = [for (final n in notes) n.toJson()];
  return backup;
}
