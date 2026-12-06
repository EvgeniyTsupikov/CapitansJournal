// lib/features/search/data/note_search.dart
//
// Поиск по тексту записей: без учёта регистра и «ё». Несколько слов —
// запись должна содержать каждое (в любом порядке и месте, «маг» найдёт
// «магний»). Результаты — новые сверху, с найденными местами для
// подсветки. Всё на устройстве.

import 'package:flutter_test_logger/features/notes/models/note.dart';

/// Найденная запись и места совпадений (начало, конец) по порядку.
class NoteMatch {
  const NoteMatch(this.note, this.ranges);

  final Note note;
  final List<(int, int)> ranges;
}

/// Строчные, «ё» → «е» (длина не меняется — места совпадают с текстом).
String _normalize(String text) => text.toLowerCase().replaceAll('ё', 'е');

/// Слова запроса; пустой запрос — пустой список.
List<String> searchTerms(String query) => _normalize(
  query,
).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toSet().toList();

/// Записи, где есть все слова запроса, новые сверху.
List<NoteMatch> searchNotes(Iterable<Note> notes, String query) {
  final terms = searchTerms(query);
  if (terms.isEmpty) return const [];
  final result = <NoteMatch>[];
  for (final note in notes) {
    final text = _normalize(note.text);
    final ranges = <(int, int)>[];
    var all = true;
    for (final term in terms) {
      var from = text.indexOf(term);
      if (from < 0) {
        all = false;
        break;
      }
      while (from >= 0) {
        ranges.add((from, from + term.length));
        from = text.indexOf(term, from + term.length);
      }
    }
    if (all) result.add(NoteMatch(note, _merge(ranges)));
  }
  result.sort((a, b) => b.note.createdAt.compareTo(a.note.createdAt));
  return result;
}

/// Места по порядку, пересекающиеся — объединены.
List<(int, int)> _merge(List<(int, int)> ranges) {
  ranges.sort((a, b) => a.$1.compareTo(b.$1));
  final merged = <(int, int)>[];
  for (final r in ranges) {
    if (merged.isNotEmpty && r.$1 <= merged.last.$2) {
      final last = merged.removeLast();
      merged.add((last.$1, r.$2 > last.$2 ? r.$2 : last.$2));
    } else {
      merged.add(r);
    }
  }
  return merged;
}

/// Кусок текста вокруг первого совпадения (для списка): не длиннее
/// [length], с «…» по краям, если обрезан; места сдвинуты под кусок.
(String, List<(int, int)>) searchSnippet(
  String text,
  List<(int, int)> ranges, {
  int length = 160,
  int before = 40,
}) {
  final flat = text.replaceAll('\n', ' ');
  if (flat.length <= length) return (flat, ranges);
  final first = ranges.isEmpty ? 0 : ranges.first.$1;
  var start = first - before;
  if (start < 0) start = 0;
  var end = start + length;
  if (end > flat.length) {
    end = flat.length;
    start = end - length < 0 ? 0 : end - length;
  }
  final prefix = start > 0 ? '…' : '';
  final suffix = end < flat.length ? '…' : '';
  final shift = prefix.length - start;
  return (
    '$prefix${flat.substring(start, end)}$suffix',
    [
      for (final (s, e) in ranges)
        if (s >= start && e <= end) (s + shift, e + shift),
    ],
  );
}
