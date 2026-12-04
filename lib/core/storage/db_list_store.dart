// lib/core/storage/db_list_store.dart
//
// Список объектов в базе SQLite (таблица `records`) с переносом из старого
// JSON в SharedPreferences.
//
// При первом обращении список один раз копируется из JSON (`key`) в базу.
// Сам JSON не удаляется и не меняется — остаётся копией на момент переноса.
// Если базы нет или она дала ошибку, список читается и пишется в JSON,
// как раньше, чтобы данные не потерялись.

import 'dart:convert';

import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/core/storage/records_database.dart';

class DbListStore<T> extends JsonListStore<T> {
  const DbListStore({
    required super.key,
    required super.fromJson,
    required super.toJson,
  });

  /// Отметка в `app_metadata`: коллекция перенесена из JSON.
  static String migratedMarker(String key) => 'records_migrated:$key';

  /// Отметка в `app_metadata`: коллекцию уже сохраняли (иначе load → null,
  /// и хранилище создаёт значения по умолчанию, как раньше).
  static String savedMarker(String key) => 'records_saved:$key';

  /// Коллекции, которые в этом запуске не удалось прочитать из базы.
  /// До перезапуска они читаются и пишутся только в JSON, чтобы не затереть
  /// данные в базе устаревшим списком.
  static final Set<String> _jsonOnly = {};

  /// Для тестов: забыть сбои прошлых запусков.
  static void resetForTests() => _jsonOnly.clear();

  Future<RecordsDatabase?> _database() async {
    if (_jsonOnly.contains(key)) return null;
    final provider = RecordsDatabase.provider;
    if (provider == null) return null;
    return provider();
  }

  @override
  Future<List<T>?> load() async {
    final db = await _database();
    if (db == null) return super.load();
    try {
      await _migrateOnce(db);
      if (await db.getMetadata(savedMarker(key)) == null) return null;
      final rows = await db.readCollection(key);
      return [
        for (final row in rows) fromJson(jsonDecode(row) as Map<String, dynamic>)
      ];
    } catch (error, stack) {
      _jsonOnly.add(key);
      DebugLog.instance.error(
          'SQLite: не удалось загрузить $key, до перезапуска — JSON',
          error, stack);
      return super.load();
    }
  }

  @override
  Future<void> save(Iterable<T> items) async {
    final db = await _database();
    if (db == null) return super.save(items);
    try {
      await db.writeCollection(
          key, [for (final item in items) jsonEncode(toJson(item))]);
      await db.setMetadata(savedMarker(key), 'true');
    } catch (error, stack) {
      DebugLog.instance.error('SQLite: не удалось сохранить $key, пишу JSON',
          error, stack);
      await super.save(items);
    }
  }

  /// Копирует список из JSON в базу, если ещё не копировали.
  Future<void> _migrateOnce(RecordsDatabase db) async {
    if (await db.getMetadata(migratedMarker(key)) != null) return;
    final legacy = await super.load();
    if (legacy != null) {
      await db.writeCollection(
          key, [for (final item in legacy) jsonEncode(toJson(item))]);
      await db.setMetadata(savedMarker(key), 'true');
      DebugLog.instance
          .info('SQLite: перенесено из JSON ($key): ${legacy.length}');
    }
    await db.setMetadata(migratedMarker(key), 'true');
  }
}
