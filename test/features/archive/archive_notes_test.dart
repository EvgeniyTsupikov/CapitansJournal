// test/features/archive/archive_notes_test.dart
//
// Архив: дерево год → месяц → день и поиск по записям.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_logger/features/archive/data/archive_notes.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

void main() {
  final notes = [
    Note(text: 'вечер', createdAt: DateTime(2026, 12, 5, 21)),
    Note(text: 'Утро', createdAt: DateTime(2026, 12, 5, 8)),
    Note(text: 'ноябрь', createdAt: DateTime(2026, 11, 30, 12)),
    Note(text: 'прошлый год', createdAt: DateTime(2025, 1, 1, 9)),
  ];

  test('дни от новых к старым, записи дня по времени', () {
    final days = archiveDays(notes);
    expect(days.map((d) => d.date), [
      DateTime(2026, 12, 5),
      DateTime(2026, 11, 30),
      DateTime(2025, 1, 1),
    ]);
    expect(days.first.notes.map((n) => n.text), ['Утро', 'вечер']);
  });

  test('дерево год → месяц → день со счётчиками', () {
    final years = archiveTree(notes);
    expect(years.map((y) => y.year), [2026, 2025]);
    expect(years.first.noteCount, 3);
    expect(years.first.dayCount, 2);
    expect(years.first.months.map((m) => m.month), [12, 11]);
    expect(years.first.months.first.noteCount, 2);
    expect(
      years.last.months.single.days.single.notes.single.text,
      'прошлый год',
    );
  });

  test('пустой список — пустое дерево', () {
    expect(archiveTree([]), isEmpty);
  });

  test('поиск без учёта регистра, пустой запрос — все записи', () {
    expect(searchNotes(notes, 'УТРО').map((n) => n.text), ['Утро']);
    expect(searchNotes(notes, '  ').length, notes.length);
    expect(searchNotes(notes, 'нет такого'), isEmpty);
  });
}
