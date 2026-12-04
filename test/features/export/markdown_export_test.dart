import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

void main() {
  Note note(String text, DateTime at) => Note(text: text, createdAt: at);

  group('buildDayMarkdown', () {
    test('frontmatter, sorted entries, multiline and location', () {
      final md = MarkdownExport.buildDayMarkdown('2026-12-03', [
        note('Вечер\n\nвторая строка', DateTime(2026, 12, 3, 21, 40)),
        note('Утро', DateTime(2026, 12, 3, 9, 5)),
        note('#location: Germany, Munich', DateTime(2026, 12, 3, 12, 0)),
      ]);

      expect(
        md,
        '---\n'
        'date: 2026-12-03\n'
        'notes: 3\n'
        'location: "Germany, Munich"\n'
        'source: captains-journal\n'
        '---\n'
        '\n'
        '## Записи\n'
        '\n'
        '- 09:05 Утро\n'
        '- 12:00 #location: Germany, Munich\n'
        '- 21:40 Вечер\n'
        '\n'
        '  вторая строка\n',
      );
    });

    test('no location property without #location', () {
      final md = MarkdownExport.buildDayMarkdown(
        '2026-01-01',
        [note('a', DateTime(2026, 1, 1, 8))],
        notesHeading: 'Notes',
      );
      expect(md, isNot(contains('location:')));
      expect(md, contains('## Notes'));
    });
  });

  test('buildDayFiles groups notes by local day', () {
    final files = MarkdownExport.buildDayFiles([
      note('b', DateTime(2026, 12, 2, 23, 59)),
      note('a', DateTime(2026, 12, 3, 0, 1)),
      note('c', DateTime(2026, 12, 3, 10)),
    ]);
    expect(files.keys, [
      "Captain's Journal/2026-12-02.md",
      "Captain's Journal/2026-12-03.md",
    ]);
    expect(files["Captain's Journal/2026-12-03.md"], contains('notes: 2'));
  });

  test('buildZip contains day files and full backup', () {
    final bytes = MarkdownExport.buildZip(
      notes: [note('a', DateTime(2026, 12, 3, 10))],
      backup: {'notes_json': '[]', 'is_dark_theme': true},
      exportedAt: DateTime.utc(2026, 12, 3, 15),
    );
    final archive = ZipDecoder().decodeBytes(bytes);
    final names = archive.files.map((f) => f.name).toList();
    expect(names, contains("Captain's Journal/2026-12-03.md"));
    expect(names, contains(MarkdownExport.backupPath));

    final backupFile = archive.findFile(MarkdownExport.backupPath)!;
    final json = jsonDecode(utf8.decode(backupFile.content as List<int>))
        as Map<String, dynamic>;
    expect(json['format'], 'captains-journal-shared-preferences');
    expect(json['exportedAt'], '2026-12-03T15:00:00.000Z');
    expect(json['data'], {'notes_json': '[]', 'is_dark_theme': true});
  });

  test('zipFileName uses the export date', () {
    expect(
      MarkdownExport.zipFileName(DateTime(2026, 3, 7, 23)),
      'captains-journal-export-2026-03-07.zip',
    );
  });
}
