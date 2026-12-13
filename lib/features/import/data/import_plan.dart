// lib/features/import/data/import_plan.dart
//
// Что из разобранного текста добавлять: повтор — запись с той же датой,
// временем (до минуты) и текстом, что уже есть в приложении или выше в
// этом же тексте. Повторы пропускаются, поэтому импорт можно повторять.
//
// [ImportReport] — итог импорта для экрана и системного журнала: только
// числа, даты и номера строк, без текста записей.

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/import/data/text_import.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

class ImportPlan {
  const ImportPlan({
    required this.parsed,
    required this.toAdd,
    required this.duplicates,
  });

  final TextImportResult parsed;

  /// Новые записи.
  final List<ImportedNote> toAdd;

  /// Сколько пропущено как повторы.
  final int duplicates;
}

ImportPlan planImport(TextImportResult parsed, Iterable<Note> existing) {
  final known = {for (final n in existing) importKey(n.createdAt, n.text)};
  final toAdd = <ImportedNote>[];
  var duplicates = 0;
  for (final note in parsed.notes) {
    if (known.add(note.key)) {
      toAdd.add(note);
    } else {
      duplicates++;
    }
  }
  return ImportPlan(parsed: parsed, toAdd: toAdd, duplicates: duplicates);
}

/// Откуда текст.
enum ImportSource { paste, file, zip }

class ImportReport {
  const ImportReport({
    required this.source,
    required this.days,
    required this.found,
    required this.added,
    required this.duplicates,
    required this.failed,
    required this.warnings,
    this.firstDay,
    this.lastDay,
  });

  factory ImportReport.from(
    ImportPlan plan, {
    required ImportSource source,
    required int added,
  }) {
    final days = plan.parsed.days..sort();
    return ImportReport(
      source: source,
      days: days.length,
      firstDay: days.isEmpty ? null : dayKey(days.first),
      lastDay: days.isEmpty ? null : dayKey(days.last),
      found: plan.parsed.notes.length,
      added: added,
      duplicates: plan.duplicates,
      failed: plan.toAdd.length - added,
      warnings: plan.parsed.warnings,
    );
  }

  final ImportSource source;
  final int days;

  /// Первый и последний день `yyyy-MM-dd`.
  final String? firstDay;
  final String? lastDay;

  /// Записей в тексте.
  final int found;
  final int added;
  final int duplicates;

  /// Не удалось сохранить.
  final int failed;
  final List<ImportWarning> warnings;

  /// Для системного журнала. Номера строк — не больше 50.
  Map<String, Object?> toJson() => {
    'source': source.name,
    'days': days,
    'first_day': firstDay,
    'last_day': lastDay,
    'found': found,
    'added': added,
    'duplicates': duplicates,
    'failed': failed,
    'warnings': warnings.length,
    'warning_lines': [
      for (final w in warnings.take(50))
        {'line': w.line, 'issue': w.issue.name, 'file': ?w.file},
    ],
  };
}
