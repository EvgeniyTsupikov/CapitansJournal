import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/notes/data/journal_database.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';

void main() {
  late NotesRepository repo;
  late NotesController notes;
  late ActionLogStore history;
  late TrashStore trash;
  final errors = <Object>[];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = NotesRepository(
      openDatabase: () => JournalDatabase(executor: NativeDatabase.memory()),
    );
    history = ActionLogStore();
    trash = TrashStore();
    errors.clear();
    notes = NotesController(
      history: history,
      trash: trash,
      repository: repo,
      onError: errors.add,
    );
    await notes.load();
  });

  tearDown(() => repo.close());

  test('add, edit, move, delete and restore update the list, trash and history',
      () async {
    expect(await notes.add(Note(text: 'Утро', createdAt: DateTime(2026, 5, 1, 8))), isTrue);
    await notes.add(Note(text: 'Вечер', createdAt: DateTime(2026, 5, 1, 20)));
    expect(notes.notes.map((n) => n.text), ['Вечер', 'Утро']);

    final morning = notes.notes.last;
    notes.updateText(morning, 'Раннее утро');
    notes.changeTime(morning, DateTime(2026, 5, 1, 21));
    expect(notes.notes.first.text, 'Раннее утро');

    notes.changeDate(morning, DateTime(2026, 4, 30, 21));
    expect(notes.groupedByDay().keys, containsAll(['2026-04-30', '2026-05-01']));

    notes.moveToTrash(morning);
    expect(notes.notes.map((n) => n.text), ['Вечер']);
    expect(trash.items.single.note.text, 'Раннее утро');

    await notes.restore(trash.items.single);
    expect(trash.items, isEmpty);
    expect(notes.notes.length, 2);

    expect(history.logs.map((l) => l.action), [
      'restore',
      'delete',
      'change_date',
      'change_time',
      'edit',
      'create',
      'create',
    ]);
    expect(errors, isEmpty);

    // Everything survived in the database.
    final reloaded = await repo.loadAll();
    expect(reloaded.map((n) => n.text).toSet(), {'Вечер', 'Раннее утро'});
  });

  test('a failed save is reported and does not change the list', () async {
    final broken = NotesController(
      history: history,
      trash: trash,
      repository: _FailingRepository(),
      onError: errors.add,
    );
    expect(await broken.add(Note(text: 'x', createdAt: DateTime(2026))), isFalse);
    expect(broken.notes, isEmpty);
    expect(errors, hasLength(1));
    expect(history.logs, isEmpty);
  });

  test('groupedByDay кэшируется и сбрасывается при изменении записей',
      () async {
    await notes.add(Note(text: 'Утро', createdAt: DateTime(2026, 5, 1, 8)));
    final first = notes.groupedByDay();
    expect(identical(first, notes.groupedByDay()), isTrue);

    await notes.add(Note(text: 'Вечер', createdAt: DateTime(2026, 5, 2, 20)));
    final second = notes.groupedByDay();
    expect(identical(first, second), isFalse);
    expect(second.keys, ['2026-05-02', '2026-05-01']);

    notes.changeDate(notes.notes.first, DateTime(2026, 5, 3, 20));
    expect(notes.groupedByDay().keys, contains('2026-05-03'));
  });
}

class _FailingRepository extends NotesRepository {
  @override
  Future<Note> add(Note note) async => throw StateError('disk full');
}
