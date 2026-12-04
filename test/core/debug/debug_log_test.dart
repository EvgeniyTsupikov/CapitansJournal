import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('debug_log_test');
    file = File('${dir.path}/${DebugLog.fileName}');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  DebugLog open() => DebugLog(openFile: () async => file);

  test('entries are written to the file and read back after a restart',
      () async {
    final log = open()
      ..info('Запуск')
      ..error('Хранилище', StateError('нет места'));
    await log.flush();

    final reopened = await open().entries();
    expect(reopened.map((e) => e.level), [DebugLevel.info, DebugLevel.error]);
    expect(reopened.first.message, 'Запуск');
    expect(reopened.last.message, contains('нет места'));
  });

  test('multi-line messages stay one line in the file', () async {
    final log = open()..warning('первая\nвторая');
    await log.flush();
    expect(file.readAsLinesSync().single, endsWith('[WARN] первая ⏎ вторая'));
  });

  test('only the last maxLines entries are kept', () async {
    final log = open();
    for (var i = 0; i < DebugLog.maxLines + 20; i++) {
      log.info('строка $i');
    }
    await log.flush();

    final entries = await open().entries();
    expect(entries.length, DebugLog.maxLines);
    expect(entries.first.message, 'строка 20');
    expect(file.readAsLinesSync().length, DebugLog.maxLines);
  });

  test('clear empties the log and the file', () async {
    final log = open()..info('что-то');
    await log.clear();
    expect(await log.entries(), isEmpty);
    expect(await open().entries(), isEmpty);
  });

  test('works in memory when files are not available', () async {
    final log = DebugLog(openFile: () async => throw const FileSystemException('нет'))
      ..info('в памяти');
    await log.flush();
    expect((await log.entries()).single.message, 'в памяти');
    expect(await log.file(), isNull);
  });
}
