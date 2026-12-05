// test/features/import/zip_import_test.dart
//
// Импорт из ZIP и экспорт текстом: всё, что выгружает экспорт (обе
// структуры папок и текст), читается обратно без потерь; копия и прочие
// файлы пропускаются; ошибки в файле дня — с именем файла.

import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/export/data/text_export.dart';
import 'package:flutter_test_logger/features/import/data/text_import.dart';
import 'package:flutter_test_logger/features/import/data/zip_import.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

void main() {
  final notes = [
    Note(text: 'Вечер', createdAt: DateTime(2025, 12, 1, 21, 5)),
    Note(
      text: 'Утро\nвторая строка\n\nпосле пустой',
      createdAt: DateTime(2025, 12, 1, 9),
    ),
    Note(
      text: 'Новый год #location: Берлин',
      createdAt: DateTime(2026, 1, 1, 0, 1),
    ),
  ];
  Set<(DateTime, String)> keys(Iterable<ImportedNote> list) => {
    for (final n in list) (n.at, n.text),
  };
  final expected = {for (final n in notes) (n.createdAt, n.text)};

  List<int> zip(ExportLayout layout) => MarkdownExport.buildZip(
    notes: notes,
    backup: {'notes_json': '[]'},
    exportedAt: DateTime(2026, 12, 5),
    layout: layout,
  );

  for (final layout in ExportLayout.values) {
    test('round trip: ${layout.name}', () {
      final result = parseZipImport(zip(layout));
      expect(keys(result.parsed.notes), expected);
      expect(result.parsed.warnings, isEmpty);
      expect(result.filesRead, 2);
      // Полная копия не импортируется.
      expect(result.filesSkipped, 1);
    });
  }

  test('export text: format and round trip', () {
    final text = buildExportText(notes);
    expect(
      text,
      '01.12.2025\n'
      '09:00: Утро\nвторая строка\n\nпосле пустой\n'
      '21:05: Вечер\n'
      '\n'
      '01.01.2026\n'
      '00:01: Новый год #location: Берлин\n',
    );
    final parsed = parseTextImport(text);
    expect(keys(parsed.notes), expected);
    expect(parsed.warnings, isEmpty);
  });

  test('day file problems are reported with the file name', () {
    final archive = Archive()
      ..addFile(
        ArchiveFile.string(
          'CapitansJournal/2025-03-14.md',
          '---\ndate: 2025-03-14\n---\n\n## Записи\n\n'
              '- 08:00 Утро\nчужая строка без отступа\n'
              '- 25:00 Неверное время\n',
        ),
      )
      ..addFile(ArchiveFile.string('notes/readme.md', 'Просто заметка'))
      ..addFile(ArchiveFile.string('photo.jpg', 'x'));
    final result = parseZipImport(ZipEncoder().encodeBytes(archive));
    expect(keys(result.parsed.notes), {
      (DateTime(2025, 3, 14, 8), 'Утро\nчужая строка без отступа'),
    });
    expect(result.filesRead, 1);
    expect(result.filesSkipped, 2);
    final w = result.parsed.warnings.single;
    expect(w.file, 'CapitansJournal/2025-03-14.md');
    expect(w.issue, ImportIssue.badTime);
    expect(w.line, 9);
  });

  test('text before the first note in a day file is reported', () {
    final result = parseObsidianDayFile(
      DateTime(2025, 3, 14),
      '---\ndate: 2025-03-14\n---\nЛишний текст\n- 08:00 Утро\n',
    );
    expect(result.notes.single.text, 'Утро');
    expect(result.warnings.single.issue, ImportIssue.unrecognized);
    expect(result.warnings.single.line, 4);
  });

  test('not a ZIP', () {
    expect(
      () => parseZipImport(utf8.encode('просто текст')),
      throwsFormatException,
    );
  });
}
