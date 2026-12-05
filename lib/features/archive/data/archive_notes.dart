// lib/features/archive/data/archive_notes.dart
//
// Записи для вкладки «Архив»: дерево год → месяц → день и поиск по тексту.
// Без виджетов — тестируется отдельно от экрана. Записи не меняются и никуда
// не переносятся: архив — только другой способ их показать.

import 'package:flutter_test_logger/features/notes/models/note.dart';

/// Записи одного дня, от ранних к поздним.
class ArchiveDay {
  ArchiveDay(this.date, this.notes);

  /// Дата без времени.
  final DateTime date;
  final List<Note> notes;
}

/// Дни одного месяца, от новых к старым.
class ArchiveMonth {
  ArchiveMonth(this.year, this.month, this.days);

  final int year;
  final int month;
  final List<ArchiveDay> days;

  int get noteCount => days.fold(0, (sum, day) => sum + day.notes.length);
}

/// Месяцы одного года, от новых к старым.
class ArchiveYear {
  ArchiveYear(this.year, this.months);

  final int year;
  final List<ArchiveMonth> months;

  int get noteCount => months.fold(0, (sum, m) => sum + m.noteCount);

  int get dayCount => months.fold(0, (sum, m) => sum + m.days.length);
}

/// Записи по дням, от нового дня к старому; внутри дня — по времени.
List<ArchiveDay> archiveDays(Iterable<Note> notes) {
  final byDay = <DateTime, List<Note>>{};
  for (final note in notes) {
    final d = note.createdAt;
    byDay.putIfAbsent(DateTime(d.year, d.month, d.day), () => []).add(note);
  }
  final days = [
    for (final entry in byDay.entries)
      ArchiveDay(
        entry.key,
        entry.value..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
      ),
  ];
  days.sort((a, b) => b.date.compareTo(a.date));
  return days;
}

/// Дерево год → месяц → день, всё от новых к старым.
List<ArchiveYear> archiveTree(Iterable<Note> notes) {
  final years = <ArchiveYear>[];
  for (final day in archiveDays(notes)) {
    if (years.isEmpty || years.last.year != day.date.year) {
      years.add(ArchiveYear(day.date.year, []));
    }
    final months = years.last.months;
    if (months.isEmpty || months.last.month != day.date.month) {
      months.add(ArchiveMonth(day.date.year, day.date.month, []));
    }
    months.last.days.add(day);
  }
  return years;
}

/// Записи, в тексте которых есть [query] (без учёта регистра).
/// Пустой запрос — все записи.
List<Note> searchNotes(Iterable<Note> notes, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return notes.toList();
  return notes.where((n) => n.text.toLowerCase().contains(q)).toList();
}
