// lib/features/import/data/text_import.dart
//
// Разбор текста за месяц из старой версии приложения («Копировать день»):
//
//   01.12.2025
//   09:41: Проснулся
//   11:33: Самолёт в 15:00
//   вторая строка той же записи
//   02.12.2025
//   08:10: Утро
//
// Строка `ДД.ММ.ГГГГ` или `ДД.ММ.ГГ` (так начинаются файлы дней в
// хранилище Obsidian, `01.12.25` — 2025 год) начинает день, строка `ЧЧ:ММ: текст` — запись,
// остальные строки — продолжение предыдущей записи. Пустые строки внутри
// записи сохраняются, по краям записи — убираются.
// Всё, что не удалось разобрать, попадает в предупреждения с номером
// строки (без текста записей).

/// Одна запись из текста.
class ImportedNote {
  const ImportedNote(this.at, this.text);

  /// Местное время записи.
  final DateTime at;
  final String text;

  /// Ключ для поиска повторов: дата, время до минуты и текст.
  String get key => importKey(at, text);
}

/// Ключ повтора: `yyyy-MM-dd HH:mm|текст`.
String importKey(DateTime at, String text) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${at.year}-${two(at.month)}-${two(at.day)} '
      '${two(at.hour)}:${two(at.minute)}|${text.trim()}';
}

/// Что не так в строке.
enum ImportIssue {
  /// Текст до первой строки с датой.
  beforeFirstDate,

  /// Строка похожа на дату, но такой даты нет (31.02.2025).
  badDate,

  /// Время вроде 25:70.
  badTime,

  /// Запись без текста.
  emptyNote,

  /// Запись под неверной датой (или до первой даты) — пропущена.
  noDate,

  /// Строка не похожа ни на запись, ни на её продолжение (файл дня из ZIP).
  unrecognized,
}

class ImportWarning {
  const ImportWarning(this.line, this.issue, {this.file});

  /// Номер строки с 1 (в своём файле, если [file] задан).
  final int line;
  final ImportIssue issue;

  /// Файл в архиве — при импорте из ZIP.
  final String? file;
}

class TextImportResult {
  const TextImportResult(this.notes, this.warnings);

  /// Записи в порядке текста.
  final List<ImportedNote> notes;
  final List<ImportWarning> warnings;

  /// Дни с записями (`DateTime` без времени), по порядку.
  List<DateTime> get days {
    final seen = <DateTime>{};
    return [
      for (final n in notes)
        if (seen.add(DateTime(n.at.year, n.at.month, n.at.day)))
          DateTime(n.at.year, n.at.month, n.at.day),
    ];
  }
}

final RegExp _datePattern = RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4}|\d{2})\s*$');
final RegExp _notePattern = RegExp(r'^(\d{1,2}):(\d{2})\s*:\s?(.*)$');

/// Разбирает текст на записи по дням.
TextImportResult parseTextImport(String input) {
  final notes = <ImportedNote>[];
  final warnings = <ImportWarning>[];
  DateTime? day;
  DateTime? at;
  int? noteLine;
  List<String>? lines;
  // Строки «до первой даты»: предупреждаем один раз.
  var warnedBeforeDate = false;

  void finish() {
    if (at == null || lines == null) return;
    final text = lines!.join('\n').trim();
    if (text.isEmpty) {
      warnings.add(ImportWarning(noteLine!, ImportIssue.emptyNote));
    } else {
      notes.add(ImportedNote(at!, text));
    }
    at = null;
    lines = null;
  }

  final rows = input
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');
  for (var i = 0; i < rows.length; i++) {
    final raw = rows[i];
    // Неразрывные пробелы и BOM из буфера обмена.
    final line = raw.replaceAll('﻿', '').replaceAll(' ', ' ').trim();
    final number = i + 1;

    final date = _datePattern.firstMatch(line);
    if (date != null) {
      finish();
      final d = int.parse(date.group(1)!);
      final m = int.parse(date.group(2)!);
      final yearText = date.group(3)!;
      // Две цифры года — 2000-е: «25» → 2025.
      final y = int.parse(yearText) + (yearText.length == 2 ? 2000 : 0);
      final parsed = DateTime(y, m, d);
      if (parsed.year != y || parsed.month != m || parsed.day != d) {
        warnings.add(ImportWarning(number, ImportIssue.badDate));
        day = null;
      } else {
        day = parsed;
      }
      continue;
    }

    final note = _notePattern.firstMatch(line);
    final noteDay = day;
    if (note != null && noteDay == null) {
      finish();
      warnings.add(ImportWarning(number, ImportIssue.noDate));
      continue;
    }
    if (note != null && noteDay != null) {
      final h = int.parse(note.group(1)!);
      final min = int.parse(note.group(2)!);
      if (h > 23 || min > 59) {
        warnings.add(ImportWarning(number, ImportIssue.badTime));
        // Строка остаётся продолжением прошлой записи — текст не теряется.
        lines?.add(raw.trimRight());
        continue;
      } else {
        finish();
        at = DateTime(noteDay.year, noteDay.month, noteDay.day, h, min);
        noteLine = number;
        lines = [note.group(3)!];
        continue;
      }
    }

    if (lines != null) {
      lines!.add(raw.trimRight());
    } else if (line.isNotEmpty) {
      if (day == null) {
        if (!warnedBeforeDate) {
          warnings.add(ImportWarning(number, ImportIssue.beforeFirstDate));
          warnedBeforeDate = true;
        }
      } else {
        // Текст после даты, но до первого времени — тоже не запись.
        warnings.add(ImportWarning(number, ImportIssue.beforeFirstDate));
      }
    }
  }
  finish();
  return TextImportResult(notes, warnings);
}
