// test/features/import/text_import_test.dart
//
// Разбор текста за месяц, поиск повторов и отчёт для системного журнала.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/import/data/import_plan.dart';
import 'package:flutter_test_logger/features/import/data/text_import.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

void main() {
  group('parseTextImport', () {
    test('splits days and notes, keeps continuation lines', () {
      final r = parseTextImport(
        '01.12.2025\n'
        '09:41: Проснулся\n'
        '11:33: Самолёт в 15:00\n'
        'вторая строка\n'
        '\n'
        '  третья с отступом\n'
        '02.12.2025\n'
        '8:10: Утро\n',
      );
      expect(r.warnings, isEmpty);
      expect(r.notes.map((n) => n.at), [
        DateTime(2025, 12, 1, 9, 41),
        DateTime(2025, 12, 1, 11, 33),
        DateTime(2025, 12, 2, 8, 10),
      ]);
      expect(r.notes[0].text, 'Проснулся');
      expect(
        r.notes[1].text,
        'Самолёт в 15:00\nвторая строка\n\n  третья с отступом',
      );
      expect(r.notes[2].text, 'Утро');
      expect(r.days, [DateTime(2025, 12, 1), DateTime(2025, 12, 2)]);
    });

    test('accepts two-digit years: dd.mm.yy', () {
      final r = parseTextImport('01.12.25\n09:41: Привет\n');
      expect(r.warnings, isEmpty);
      expect(r.notes.single.at, DateTime(2025, 12, 1, 9, 41));
    });

    test('handles CRLF, BOM and non-breaking spaces', () {
      final r = parseTextImport('﻿01.12.2025\r\n09:41: Привет\r\n');
      expect(r.notes.single.text, 'Привет');
      expect(r.notes.single.at, DateTime(2025, 12, 1, 9, 41));
    });

    test('reports lines it cannot use, by line number', () {
      final r = parseTextImport(
        'Заголовок\n'
        '31.02.2025\n'
        '10:00: под неверной датой\n'
        '01.03.2025\n'
        'до времени\n'
        '25:99: время неверное\n'
        '10:00:\n'
        '11:00: есть\n',
      );
      expect(
        [for (final w in r.warnings) (w.line, w.issue)],
        [
          (1, ImportIssue.beforeFirstDate),
          (2, ImportIssue.badDate),
          (3, ImportIssue.noDate),
          (5, ImportIssue.beforeFirstDate),
          (6, ImportIssue.badTime),
          (7, ImportIssue.emptyNote),
        ],
      );
      expect(r.notes.single.text, 'есть');
    });

    test('empty text gives nothing', () {
      final r = parseTextImport('  \n');
      expect(r.notes, isEmpty);
      expect(r.warnings, isEmpty);
    });
  });

  group('planImport', () {
    test('skips notes already in the app and repeats within the text', () {
      final parsed = parseTextImport(
        '01.12.2025\n'
        '09:41: Проснулся\n'
        '10:00: Новое\n'
        '10:00: Новое\n'
        '11:00: Проснулся\n',
      );
      final existing = [
        Note(text: 'Проснулся', createdAt: DateTime(2025, 12, 1, 9, 41, 30)),
      ];
      final plan = planImport(parsed, existing);
      expect(plan.toAdd.map((n) => n.at), [
        DateTime(2025, 12, 1, 10),
        DateTime(2025, 12, 1, 11),
      ]);
      expect(plan.duplicates, 2);
    });
  });

  test('report has counts and dates, but no note text', () {
    final parsed = parseTextImport(
      'Секрет\n'
      '02.12.2025\n09:00: Секретный текст\n'
      '01.12.2025\n09:00: Ещё секрет\n',
    );
    final plan = planImport(parsed, const []);
    final report = ImportReport.from(
      plan,
      source: ImportSource.paste,
      added: 1,
    );
    final json = report.toJson();
    expect(json['days'], 2);
    expect(json['first_day'], '2025-12-01');
    expect(json['last_day'], '2025-12-02');
    expect(json['found'], 2);
    expect(json['added'], 1);
    expect(json['failed'], 1);
    expect(json['warnings'], 1);
    expect(jsonEncode(json), isNot(contains('екрет')));
  });
}
