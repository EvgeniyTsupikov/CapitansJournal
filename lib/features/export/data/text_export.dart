// lib/features/export/data/text_export.dart
//
// Экспорт текстом: записи в формате «Импорта текстом» — строка с датой
// `ДД.ММ.ГГГГ` начинает день, дальше записи `ЧЧ:ММ: текст` по времени,
// между днями — пустая строка. Такой текст снова читается импортом.

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

/// Текст для копирования; дни и записи по возрастанию времени.
String buildExportText(List<Note> notes) {
  final sorted = [...notes]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final out = StringBuffer();
  String? currentDay;
  for (final note in sorted) {
    final day = MarkdownExport.dayKey(note.createdAt);
    if (day != currentDay) {
      if (currentDay != null) out.writeln();
      out.writeln(formatDayKey(day));
      currentDay = day;
    }
    out.writeln('${formatTime(note.createdAt)}: ${note.text.trimRight()}');
  }
  return out.toString();
}
