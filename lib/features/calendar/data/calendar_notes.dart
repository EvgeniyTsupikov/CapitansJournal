// lib/features/calendar/data/calendar_notes.dart
//
// Обработка записей для календаря: группировка по дням месяца,
// поиск команд вроде #location, текст дня для копирования.
// Без виджетов — тестируется отдельно от экрана.

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

/// Записи [month] по дням (1–31), внутри дня — от ранних к поздним.
Map<int, List<Note>> notesByDayOfMonth(Iterable<Note> notes, DateTime month) {
  final byDay = <int, List<Note>>{};
  for (final note in notes) {
    if (note.createdAt.year == month.year &&
        note.createdAt.month == month.month) {
      byDay.putIfAbsent(note.createdAt.day, () => []).add(note);
    }
  }
  for (final dayNotes in byDay.values) {
    dayNotes.sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }
  return byDay;
}

/// Первое значение `#имя: значение` среди записей дня или null.
/// Значение заканчивается переводом строки, следующей `#` или концом текста.
String? extractCommandValue(List<Note> dayNotes, String commandName) {
  final pattern =
      RegExp('#$commandName:\\s*(.+?)(?:\\n|#|\$)', caseSensitive: false);
  for (final note in dayNotes) {
    final match = pattern.firstMatch(note.text);
    if (match != null) return match.group(1)?.trim();
  }
  return null;
}

/// Записи дня строками `ЧЧ:ММ: текст` для буфера обмена.
String notesTextForDay(List<Note> notes) =>
    notes.map((n) => '${formatTime(n.createdAt)}: ${n.text}').join('\n');

/// Новый текст записи с локацией дня.
class LocationChange {
  const LocationChange(this.note, this.text);

  /// Запись, в которую записывается локация.
  final Note note;

  /// Её новый текст.
  final String text;
}

/// Как записать локацию в записи дня. Сами записи не меняются —
/// сохранить новый текст должен вызывающий код.
///
/// Если `#location:` уже есть — заменяет значение в этой записи,
/// иначе добавляет `#location: …` первой строкой первой записи дня.
/// Возвращает null, если записей нет.
LocationChange? applyLocation(List<Note> dayNotes, String location) {
  for (final note in dayNotes) {
    if (note.text.contains(RegExp(r'#location:', caseSensitive: false))) {
      return LocationChange(
        note,
        note.text.replaceAll(
          RegExp(r'#location:\s*[^\n#]+', caseSensitive: false),
          '#location: $location',
        ),
      );
    }
  }
  if (dayNotes.isEmpty) return null;
  final first = dayNotes.first;
  return LocationChange(first, '#location: $location\n${first.text}');
}

/// Клетки сетки месяца по неделям с понедельника: числа дней, а до первого
/// числа и после последнего — null, чтобы недель было целое число.
List<int?> monthGridCells(DateTime month) {
  final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
  // DateTime.weekday: понедельник = 1, воскресенье = 7.
  final leading = DateTime(month.year, month.month, 1).weekday - 1;
  final cells = <int?>[
    for (var i = 0; i < leading; i++) null,
    for (var day = 1; day <= daysInMonth; day++) day,
  ];
  while (cells.length % 7 != 0) {
    cells.add(null);
  }
  return cells;
}
