import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/data/journal_database.dart';
import 'package:flutter_test_logger/data/notes_repository.dart';

/// Каждый тест получает свою пустую базу записей в памяти.
void useInMemoryNotes() {
  setUp(() {
    NotesRepository.instance = NotesRepository(
      openDatabase: () =>
          JournalDatabase(executor: NativeDatabase.memory()),
    );
  });
  tearDown(() => NotesRepository.instance.close());
}
