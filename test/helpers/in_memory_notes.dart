import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/records_database.dart';

import 'package:flutter_test_logger/features/notes/data/journal_database.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';

/// Каждый тест получает свою пустую базу в памяти: записи и списки
/// остальных функций (корзина, журнал, квесты…) хранятся в ней, как в
/// приложении.
void useInMemoryNotes() {
  setUp(() {
    DbListStore.resetForTests();
    NotesRepository.instance = NotesRepository(
      openDatabase: () =>
          JournalDatabase(executor: NativeDatabase.memory()),
    );
    RecordsDatabase.provider =
        () => NotesRepository.instance.recordsDatabase();
  });
  tearDown(() async {
    RecordsDatabase.provider = null;
    await NotesRepository.instance.close();
  });
}
