import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/notes/data/journal_database.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

void main() {
  late JournalDatabase db;
  late NotesRepository repo;

  setUp(() {
    db = JournalDatabase(executor: NativeDatabase.memory());
    repo = NotesRepository(openDatabase: () => db);
  });

  tearDown(() => repo.close());

  test('old JSON notes are moved into the database once, JSON is kept',
      () async {
    final legacy = jsonEncode([
      {'text': 'Старая', 'createdAt': DateTime.utc(2025, 5, 1, 10).toIso8601String()},
      {'text': 'Ещё старая', 'createdAt': DateTime.utc(2025, 5, 2, 9).toIso8601String()},
    ]);
    SharedPreferences.setMockInitialValues({'notes_json': legacy});

    final notes = await repo.loadAll();
    expect(repo.isLegacyMode, isFalse);
    expect(notes.map((n) => n.text), ['Ещё старая', 'Старая']);
    expect(notes.every((n) => n.id != null), isTrue);
    expect(notes.last.createdAt, DateTime.utc(2025, 5, 1, 10).toLocal());

    // The JSON stays as a backup and is not imported a second time.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('notes_json'), legacy);
    expect((await repo.loadAll()).length, 2);
  });

  test('add, edit, move, delete and restore are stored in the database',
      () async {
    SharedPreferences.setMockInitialValues({});

    final added = await repo.add(
      Note(text: 'Запись', createdAt: DateTime(2026, 3, 1, 8, 30)),
    );
    expect(added.id, isNotNull);
    expect(added.createdAt, DateTime(2026, 3, 1, 8, 30));

    added.text = 'Изменённая';
    await repo.updateText(added);
    added.createdAt = DateTime(2026, 3, 2, 21, 15);
    await repo.updateDateTime(added);

    var stored = (await repo.loadAll()).single;
    expect(stored.text, 'Изменённая');
    expect(stored.createdAt, DateTime(2026, 3, 2, 21, 15));

    await repo.remove(stored);
    expect(await repo.loadAll(), isEmpty);

    final restored = await repo.restore(stored);
    expect(restored.id, stored.id);
    stored = (await repo.loadAll()).single;
    expect(stored.text, 'Изменённая');
  });

  test('a trash note without id is restored as a new note', () async {
    SharedPreferences.setMockInitialValues({});
    final restored = await repo.restore(
      Note(text: 'Из старой корзины', createdAt: DateTime(2025, 1, 1, 12)),
    );
    expect(restored.id, isNotNull);
    expect((await repo.loadAll()).single.text, 'Из старой корзины');
  });

  test('falls back to JSON when the database cannot be opened', () async {
    SharedPreferences.setMockInitialValues({
      'notes_json': jsonEncode([
        {'text': 'Из JSON', 'createdAt': DateTime.utc(2025, 1, 1).toIso8601String()},
      ]),
    });
    final broken = NotesRepository(
      openDatabase: () => throw StateError('no database'),
    );
    final notes = <Note>[...await broken.loadAll()];
    broken.legacySnapshot = () => notes;

    expect(broken.isLegacyMode, isTrue);
    expect(notes.single.text, 'Из JSON');

    final added = await broken.add(
      Note(text: 'Новая', createdAt: DateTime(2026, 1, 1)),
    );
    notes.add(added);

    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString('notes_json')!) as List;
    expect(saved.map((e) => e['text']), ['Из JSON', 'Новая']);
  });
}
