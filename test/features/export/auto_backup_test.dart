// Автокопия: когда пора, ограничение числа копий, запасная папка.

import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/export/data/auto_backup.dart';
import 'package:flutter_test_logger/features/export/data/backup_restore.dart';
import 'package:flutter_test_logger/features/notes/data/journal_database.dart';

void main() {
  late Directory root;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    root = await Directory.systemTemp.createTemp('auto_backup_test');
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  AutoBackup make(DateTime now) => AutoBackup(
    clock: () => now,
    fallbackDirectory: () async => Directory('${root.path}/fallback'),
  );

  test('выключена — копию не делает', () async {
    final result = await make(DateTime(2026, 12, 14)).runIfDue(notes: const []);
    expect(result.status, AutoBackupStatus.skipped);
  });

  test('включена: первая копия сразу, следующая — через 7 дней', () async {
    await AutoBackup.setEnabled(true);
    await AutoBackup.setDirectory('${root.path}/chosen');

    final first = await make(DateTime(2026, 12, 1)).runIfDue(notes: const []);
    expect(first.status, AutoBackupStatus.saved);
    expect(first.path, endsWith('captains-journal-auto-2026-12-01.zip'));

    final tooSoon = await make(DateTime(2026, 12, 7)).runIfDue(notes: const []);
    expect(tooSoon.status, AutoBackupStatus.skipped);

    final later = await make(DateTime(2026, 12, 8)).runIfDue(notes: const []);
    expect(later.status, AutoBackupStatus.saved);
  });

  test('копия читается восстановлением', () async {
    await AutoBackup.setEnabled(true);
    await AutoBackup.setDirectory('${root.path}/chosen');
    final result = await make(DateTime(2026, 12, 1)).runIfDue(notes: const []);
    final archive = ZipDecoder().decodeBytes(
      await File(result.path!).readAsBytes(),
    );
    expect(BackupContents.fromZip(archive), isNotNull);
  });

  test('хранятся только последние копии', () async {
    await AutoBackup.setEnabled(true);
    final dir = '${root.path}/chosen';
    await AutoBackup.setDirectory(dir);
    for (var week = 0; week < 6; week++) {
      await make(
        DateTime(2026, 1, 1).add(Duration(days: 7 * week)),
      ).runIfDue(notes: const []);
    }
    final names = [
      for (final f in Directory(dir).listSync()) f.uri.pathSegments.last,
    ]..sort();
    expect(names, hasLength(AutoBackup.keep));
    expect(names.first, 'captains-journal-auto-2026-01-15.zip');
    expect(names.last, 'captains-journal-auto-2026-02-05.zip');
  });

  test('папка недоступна — копия в запасной папке', () async {
    await AutoBackup.setEnabled(true);
    // Вместо папки — файл: создать каталог по этому пути нельзя.
    final blocker = File('${root.path}/blocker')..writeAsStringSync('x');
    await AutoBackup.setDirectory('${blocker.path}/sub');
    final result = await make(DateTime(2026, 12, 1)).runIfDue(notes: const []);
    expect(result.status, AutoBackupStatus.savedInFallback);
    expect(result.path, contains('/fallback/'));
  });

  test(
    'проверка целостности: здоровая база — без проблем, битая строка — найдена',
    () async {
      final db = JournalDatabase(executor: NativeDatabase.memory());
      addTearDown(db.close);
      await db.writeCollection('quests_json', ['{"id":"a"}']);
      expect(await db.integrityProblems(), isEmpty);
      await db.customStatement(
        "INSERT INTO records (collection, position, data) VALUES ('quests_json', 5, '{oops')",
      );
      expect(await db.integrityProblems(), ['records quests_json: 1']);
    },
  );
}
