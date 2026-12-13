// lib/features/notes/data/notes_repository.dart
//
// Хранилище записей для экранов приложения.
//
// Основное хранилище — SQLite (Drift, [JournalDatabase]). При первом запуске
// записи один раз переносятся из старого JSON (`notes_json` в
// SharedPreferences) в базу в одной транзакции. Сам JSON не удаляется и
// остаётся резервной копией на момент переноса.
//
// Если базу открыть не удалось (или перенос упал), репозиторий переходит
// в «старый режим»: читает и пишет `notes_json`, как раньше, чтобы записи
// не потерялись и приложение продолжало работать.
//
// Время в интерфейсе: экраны группируют и показывают записи по
// `Note.createdAt` (локальное время). Для записей из базы это время записи
// `entry_at` (его можно менять), а момент создания хранится в базе отдельно.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/features/notes/data/database_encryption.dart';
import 'package:flutter_test_logger/features/notes/data/journal_database.dart';

class NotesRepository {
  NotesRepository({JournalDatabase Function()? openDatabase})
    : _openDatabase = openDatabase ?? (() => JournalDatabase());

  /// Общий экземпляр приложения. Тесты подменяют его базой в памяти.
  static NotesRepository instance = NotesRepository();

  static const String legacyNotesKey = JournalDatabase.legacyNotesKey;

  final JournalDatabase Function() _openDatabase;
  JournalDatabase? _db;
  Future<void>? _ready;
  bool _legacyMode = false;

  /// true — база недоступна, данные читаются и пишутся в старый JSON.
  bool get isLegacyMode => _legacyMode;

  /// Открывает базу и переносит старые записи (один раз за запуск).
  Future<void> ensureReady() => _ready ??= _init();

  Future<void> _init() async {
    try {
      final db = _openDatabase();
      final prefs = await SharedPreferences.getInstance();
      final moved = await db.migrateLegacyNotes(
        prefs.getString(legacyNotesKey),
      );
      _db = db;
      if (DatabaseEncryption.active) await _purgePlainCopies(db, prefs);
      DebugLog.instance.info(
        moved > 0
            ? 'SQLite: перенесено записей из JSON: $moved'
            : 'SQLite: база открыта',
      );
    } catch (error, stack) {
      _legacyMode = true;
      DebugLog.instance.error(
        'SQLite недоступна, запасной режим (notes_json)',
        error,
        stack,
      );
    }
  }

  /// При шифровании убирает открытые JSON-копии из SharedPreferences, но
  /// только тех данных, что уже перенесены в базу (есть отметка миграции).
  Future<void> _purgePlainCopies(
    JournalDatabase db,
    SharedPreferences prefs,
  ) async {
    final notesDone =
        await db.getMetadata(JournalDatabase.legacyMigrationMarker) != null;
    for (final key in prefs.getKeys().toList()) {
      final String marker;
      if (key == legacyNotesKey || key == 'active_notes') {
        if (!notesDone) continue;
        marker = JournalDatabase.legacyMigrationMarker;
      } else if (key.endsWith('_json')) {
        marker = DbListStore.migratedMarker(key);
      } else {
        continue;
      }
      if (await db.getMetadata(marker) != null) await prefs.remove(key);
    }
  }

  /// База для списков остальных функций (`records`); null в запасном режиме.
  Future<JournalDatabase?> recordsDatabase() async {
    await ensureReady();
    return _db;
  }

  /// Все активные записи, новые сверху. `createdAt` — локальное время записи.
  Future<List<Note>> loadAll() async {
    await ensureReady();
    final db = _db;
    if (db == null) return _loadLegacy();
    final notes = await db.getAllActiveNotes();
    return [for (final n in notes) _forUi(n)];
  }

  /// Создаёт запись; возвращает её с id из базы.
  Future<Note> add(Note note) async {
    await ensureReady();
    final db = _db;
    if (db == null) {
      await _saveLegacyAll(extra: note);
      return note;
    }
    final created = await db.createActiveNote(
      text: note.text,
      entryAt: note.createdAt,
    );
    return _forUi(created);
  }

  /// Сохраняет новый текст записи.
  Future<void> updateText(Note note) async {
    await ensureReady();
    final db = _db;
    if (db == null) return _saveLegacyAll();
    final id = note.id;
    if (id == null) return;
    await db.updateActiveNoteText(id, note.text);
  }

  /// Сохраняет новые дату/время записи (`note.createdAt`).
  Future<void> updateDateTime(Note note) async {
    await ensureReady();
    final db = _db;
    if (db == null) return _saveLegacyAll();
    final id = note.id;
    if (id == null) return;
    await db.moveActiveNote(id, note.createdAt);
  }

  /// Убирает запись из активных (в корзину).
  Future<void> remove(Note note) async {
    await ensureReady();
    final db = _db;
    if (db == null) return _saveLegacyAll();
    final id = note.id;
    if (id == null) return;
    await db.deleteActiveNote(id);
  }

  /// Возвращает запись из корзины. Записи без id (из старой корзины)
  /// создаются заново; возвращается запись с актуальным id.
  Future<Note> restore(Note note) async {
    await ensureReady();
    final db = _db;
    if (db == null) {
      await _saveLegacyAll(extra: note);
      return note;
    }
    final id = note.id;
    if (id != null && await db.restoreActiveNote(id, note.text)) {
      return note;
    }
    final created = await db.createActiveNote(
      text: note.text,
      entryAt: note.createdAt,
    );
    return _forUi(created);
  }

  // ── Старый режим (JSON) ──────────────────────────────────────

  /// Текущий список записей экрана. В старом режиме после каждого
  /// изменения он целиком пишется в JSON, как раньше.
  List<Note> Function()? legacySnapshot;

  Future<List<Note>> _loadLegacy() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(legacyNotesKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Note.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveLegacyAll({Note? extra}) async {
    final snapshot = legacySnapshot;
    if (snapshot == null) return;
    await _writeLegacy([...snapshot(), if (extra != null) extra]);
  }

  Future<void> _writeLegacy(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      legacyNotesKey,
      jsonEncode(notes.map((e) => e.toJson()).toList()),
    );
  }

  static Note _forUi(Note n) => Note(
    id: n.id,
    text: n.text,
    createdAt: n.entryAt.toLocal(),
    entryAt: n.entryAt,
    entryTimezone: n.entryTimezone,
    updatedAt: n.updatedAt,
    deletedAt: n.deletedAt,
  );

  /// Закрывает базу (для тестов).
  Future<void> close() async {
    await _db?.close();
    _db = null;
    _ready = null;
  }
}
