// test/features/export/export_period_test.dart
//
// Период экспорта: границы дня, месяца, года и промежутка, имя файла и
// ZIP без полной копии.

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/export/data/export_period.dart';
import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

void main() {
  final notes = [
    Note(text: 'Конец февраля', createdAt: DateTime(2025, 2, 28, 23, 59)),
    Note(text: 'Начало марта', createdAt: DateTime(2025, 3, 1, 0, 0)),
    Note(text: 'Середина марта', createdAt: DateTime(2025, 3, 14, 12)),
    Note(text: 'Конец марта', createdAt: DateTime(2025, 3, 31, 23, 59)),
    Note(text: 'Апрель', createdAt: DateTime(2025, 4, 1, 0, 0)),
    Note(text: 'Следующий год', createdAt: DateTime(2026, 1, 1, 8)),
  ];
  List<String> texts(ExportPeriod p) => [
    for (final n in p.filter(notes)) n.text,
  ];

  test('all keeps every note and has no file suffix', () {
    const period = ExportPeriod.all();
    expect(period.filter(notes), hasLength(notes.length));
    expect(period.fileSuffix, isNull);
    expect(period.isAll, isTrue);
  });

  test('day includes the whole local day only', () {
    final period = ExportPeriod.day(DateTime(2025, 3, 14, 18));
    expect(texts(period), ['Середина марта']);
    expect(period.fileSuffix, '2025-03-14');
  });

  test('month includes first and last minute, not neighbours', () {
    final period = ExportPeriod.month(2025, 3);
    expect(texts(period), ['Начало марта', 'Середина марта', 'Конец марта']);
    expect(period.fileSuffix, '2025-03');
    expect(period.lastDay, DateTime(2025, 3, 31));
  });

  test('December rolls over to the next year', () {
    final period = ExportPeriod.month(2025, 12);
    expect(period.contains(DateTime(2025, 12, 31, 23, 59)), isTrue);
    expect(period.contains(DateTime(2026, 1, 1)), isFalse);
  });

  test('year', () {
    final period = ExportPeriod.year(2025);
    expect(texts(period), hasLength(5));
    expect(period.fileSuffix, '2025');
  });

  test('range includes both days, order does not matter', () {
    final period = ExportPeriod.range(
      DateTime(2025, 4, 1, 15),
      DateTime(2025, 3, 14),
    );
    expect(texts(period), ['Середина марта', 'Конец марта', 'Апрель']);
    expect(period.fileSuffix, '2025-03-14_2025-04-01');
    expect(
      period,
      ExportPeriod.range(DateTime(2025, 3, 14), DateTime(2025, 4, 1)),
    );
  });

  test('ZIP without backup has only day files; name shows the period', () {
    final bytes = MarkdownExport.buildZip(
      notes: ExportPeriod.month(2025, 3).filter(notes),
      backup: null,
      exportedAt: DateTime(2026, 12, 5),
    );
    final names = ZipDecoder().decodeBytes(bytes).map((f) => f.name).toList();
    expect(names, [
      'CapitansJournal/2025-03-01.md',
      'CapitansJournal/2025-03-14.md',
      'CapitansJournal/2025-03-31.md',
    ]);
    expect(
      MarkdownExport.zipFileName(
        DateTime(2026, 12, 5),
        periodSuffix: '2025-03',
      ),
      'captains-journal-export-2025-03.zip',
    );
  });
}
