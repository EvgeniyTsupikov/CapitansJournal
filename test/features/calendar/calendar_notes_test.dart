// test/features/calendar/calendar_notes_test.dart
//
// Обработка записей для календаря: группировка, #location, текст дня.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_notes.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

void main() {
  test('notesByDayOfMonth берёт только нужный месяц и сортирует по времени', () {
    final notes = [
      Note(text: 'b', createdAt: DateTime(2025, 12, 1, 12)),
      Note(text: 'a', createdAt: DateTime(2025, 12, 1, 9)),
      Note(text: 'c', createdAt: DateTime(2025, 12, 31, 23, 59)),
      Note(text: 'other', createdAt: DateTime(2025, 11, 30)),
      Note(text: 'next year', createdAt: DateTime(2026, 12, 1)),
    ];
    final byDay = notesByDayOfMonth(notes, DateTime(2025, 12));
    expect(byDay.keys.toSet(), {1, 31});
    expect(byDay[1]!.map((n) => n.text), ['a', 'b']);
  });

  test('extractCommandValue находит первое значение', () {
    final notes = [
      Note(text: 'без команды', createdAt: DateTime(2025, 1, 1)),
      Note(text: '#location: Munich\nдальше', createdAt: DateTime(2025, 1, 1)),
      Note(text: '#location: Kiev\n', createdAt: DateTime(2025, 1, 1)),
    ];
    expect(extractCommandValue(notes, 'location'), 'Munich');
    expect(extractCommandValue(notes, 'mood'), isNull);
  });

  test('extractCommandValue — команда в конце записи без перевода строки', () {
    Note note(String text) => Note(text: text, createdAt: DateTime(2025, 1, 1));
    expect(extractCommandValue([note('#location: Munich')], 'location'),
        'Munich');
    expect(extractCommandValue([note('утро #location: Kiev')], 'location'),
        'Kiev');
    expect(
        extractCommandValue([note('#location: Lviv #mood: ok')], 'location'),
        'Lviv');
  });

  test('notesTextForDay — строки ЧЧ:ММ: текст', () {
    final notes = [
      Note(text: 'one', createdAt: DateTime(2025, 1, 1, 9, 5)),
      Note(text: 'two', createdAt: DateTime(2025, 1, 1, 18, 30)),
    ];
    expect(notesTextForDay(notes), '09:05: one\n18:30: two');
    expect(notesTextForDay([]), '');
  });

  group('applyLocation', () {
    test('заменяет существующую локацию', () {
      final note = Note(
          text: 'утро\n#location: Kiev\nвечер',
          createdAt: DateTime(2025, 1, 1));
      final changed = applyLocation([note], 'Munich')!;
      expect(changed.note, same(note));
      expect(changed.text, 'утро\n#location: Munich\nвечер');
      expect(note.text, 'утро\n#location: Kiev\nвечер',
          reason: 'запись не меняется, текст сохраняет вызывающий код');
    });

    test('без локации добавляет её в первую запись дня', () {
      final first = Note(text: 'первая', createdAt: DateTime(2025, 1, 1, 8));
      final second = Note(text: 'вторая', createdAt: DateTime(2025, 1, 1, 9));
      final changed = applyLocation([first, second], 'Airport')!;
      expect(changed.note, same(first));
      expect(changed.text, '#location: Airport\nпервая');
    });

    test('пустой день — ничего не меняет', () {
      expect(applyLocation([], 'X'), isNull);
    });
  });

  group('monthGridCells', () {
    test('неделя с понедельника, пустые клетки до 1-го и после 31-го', () {
      // 1 декабря 2026 — вторник.
      final cells = monthGridCells(DateTime(2026, 12));
      expect(cells.length, 35);
      expect(cells.first, isNull);
      expect(cells[1], 1);
      expect(cells[31], 31);
      expect(cells.sublist(32), [null, null, null]);
    });

    test('февраль с понедельника — ровно четыре недели без пустых клеток',
        () {
      final cells = monthGridCells(DateTime(2027, 2));
      expect(cells, [for (var d = 1; d <= 28; d++) d]);
    });

    test('месяц с воскресенья — шесть пустых клеток в начале', () {
      // 1 ноября 2026 — воскресенье.
      final cells = monthGridCells(DateTime(2026, 11));
      expect(cells.take(7), [null, null, null, null, null, null, 1]);
      expect(cells.length, 42);
    });
  });
}
