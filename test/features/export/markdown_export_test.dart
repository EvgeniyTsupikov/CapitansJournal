import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/import/data/text_import.dart';
import 'package:flutter_test_logger/features/import/data/zip_import.dart';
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
      final md = MarkdownExport.buildDayMarkdown('2026-01-01', [
        note('a', DateTime(2026, 1, 1, 8)),
      ], notesHeading: 'Notes');
      expect(md, isNot(contains('location:')));
      expect(md, contains('## Notes'));
    });
  });

  test('day summary goes before the notes', () {
    final files = MarkdownExport.buildDayFiles(
      [note('a', DateTime(2026, 1, 1, 8)), note('b', DateTime(2026, 1, 2, 8))],
      summaryHeading: 'Итог дня',
      summaries: {'2026-01-01': ' Хороший день '},
    );
    final first = files['CapitansJournal/2026-01-01.md']!;
    expect(first, contains('## Итог дня\n\nХороший день\n\n## Записи'));
    expect(files['CapitansJournal/2026-01-02.md'], isNot(contains('Итог')));
  });

  test('summaries go into the ZIP and are not imported as notes', () {
    final bytes = MarkdownExport.buildZip(
      notes: [note('Утро', DateTime(2026, 12, 1, 8))],
      backup: null,
      exportedAt: DateTime(2026, 12, 6),
      summaryHeading: 'Итог дня',
      summaries: {'2026-12-01': 'Хороший день\nи ещё строка'},
      summaryFiles: {
        '${MarkdownExport.summariesFolder}/2026-W49.md':
            MarkdownExport.buildSummaryFile(
              period: 'week',
              start: '2026-11-30',
              end: '2026-12-06',
              title: 'Итог недели · Неделя 49',
              text: 'Неделя прошла',
            ),
      },
    );
    final archive = ZipDecoder().decodeBytes(bytes);
    final week = archive.findFile('CapitansJournal/summaries/2026-W49.md')!;
    final weekText = utf8.decode(week.content as List<int>);
    expect(weekText, contains('period: week'));
    expect(weekText, contains('# Итог недели · Неделя 49\n\nНеделя прошла'));

    final imported = parseZipImport(bytes);
    expect(imported.parsed.notes.map((n) => n.text), ['Утро']);
    expect(imported.parsed.warnings, isEmpty);
    expect(imported.filesRead, 1);
  });

  test('buildDayFiles groups notes by local day', () {
    final files = MarkdownExport.buildDayFiles([
      note('b', DateTime(2026, 12, 2, 23, 59)),
      note('a', DateTime(2026, 12, 3, 0, 1)),
      note('c', DateTime(2026, 12, 3, 10)),
    ]);
    expect(files.keys, [
      "CapitansJournal/2026-12-02.md",
      "CapitansJournal/2026-12-03.md",
    ]);
    expect(files["CapitansJournal/2026-12-03.md"], contains('notes: 2'));
  });

  test('buildZip contains day files and full backup', () {
    final bytes = MarkdownExport.buildZip(
      notes: [note('a', DateTime(2026, 12, 3, 10))],
      backup: {'notes_json': '[]', 'is_dark_theme': true},
      exportedAt: DateTime.utc(2026, 12, 3, 15),
    );
    final archive = ZipDecoder().decodeBytes(bytes);
    final names = archive.files.map((f) => f.name).toList();
    expect(names, contains("CapitansJournal/2026-12-03.md"));
    expect(names, contains(MarkdownExport.backupPath));

    final backupFile = archive.findFile(MarkdownExport.backupPath)!;
    final json =
        jsonDecode(utf8.decode(backupFile.content as List<int>))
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

  test('by year and month: vault paths, dd.mm.yy, re-importable', () {
    final notes = [
      Note(text: 'Вечер', createdAt: DateTime(2025, 12, 1, 21, 5)),
      Note(text: 'Утро\nвторая строка', createdAt: DateTime(2025, 12, 1, 9)),
      Note(text: 'Новый год', createdAt: DateTime(2026, 1, 1, 0, 1)),
    ];
    final files = MarkdownExport.buildDayFiles(
      notes,
      layout: ExportLayout.byYearMonth,
    );
    expect(files.keys, ['2025/2025.12/01.md', '2026/2026.01/01.md']);
    expect(
      files['2025/2025.12/01.md'],
      '01.12.25\n09:00: Утро\nвторая строка\n21:05: Вечер\n',
    );

    // Файлы снова разбираются «Импортом текстом».
    final parsed = parseTextImport(files.values.join());
    expect(parsed.warnings, isEmpty);
    expect(
      [for (final n in parsed.notes) (n.at, n.text)],
      [
        (DateTime(2025, 12, 1, 9), 'Утро\nвторая строка'),
        (DateTime(2025, 12, 1, 21, 5), 'Вечер'),
        (DateTime(2026, 1, 1, 0, 1), 'Новый год'),
      ],
    );
  });
}
