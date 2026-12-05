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

/// Записывает локацию в записи дня и возвращает изменённую запись.
///
/// Если `#location:` уже есть — заменяет значение в этой записи,
/// иначе добавляет `#location: …` первой строкой первой записи дня.
/// Возвращает null, если записей нет. Текст меняется прямо в объекте
/// записи — сохранить его должен вызывающий код.
Note? applyLocation(List<Note> dayNotes, String location) {
  for (final note in dayNotes) {
    if (note.text.contains(RegExp(r'#location:', caseSensitive: false))) {
      note.text = note.text.replaceAll(
        RegExp(r'#location:\s*[^\n#]+', caseSensitive: false),
        '#location: $location',
      );
      return note;
    }
  }
  if (dayNotes.isEmpty) return null;
  final first = dayNotes.first;
  first.text = '#location: $location\n${first.text}';
  return first;
}
