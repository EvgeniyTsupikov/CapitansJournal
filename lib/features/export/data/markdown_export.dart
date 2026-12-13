// lib/features/export/data/markdown_export.dart
//
// Экспорт записей в Markdown для хранилища Obsidian и полная резервная копия.
// Только читает данные; сам архив сохраняет/отправляет вызывающий код.
//
// Две структуры папок ([ExportLayout]):
//   - одна папка: `CapitansJournal/ГГГГ-ММ-ДД.md` — свойства дня (date,
//     notes, location) и записи списком;
//   - по годам и месяцам: `ГГГГ/ГГГГ.ММ/ДД.md` — как в хранилище, которое
//     вели вручную: первая строка — дата `дд.мм.гг`, дальше записи
//     `ЧЧ:ММ: текст`, как «Копировать день». Такой файл снова читается
//     «Импортом текстом».

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';

/// Структура папок в архиве.
enum ExportLayout {
  /// `CapitansJournal/ГГГГ-ММ-ДД.md`.
  flat,

  /// `ГГГГ/ГГГГ.ММ/ДД.md`, текст начинается с `дд.мм.гг`.
  byYearMonth,
}

class MarkdownExport {
  /// Папка с файлами дней внутри архива — её можно целиком положить в хранилище.
  static const String vaultFolder = "CapitansJournal";

  /// Итоги недель, месяцев и лет: `CapitansJournal/summaries/2026-W49.md`,
  /// `…/2026-12.md`, `…/2026.md`. Импорт из ZIP эту папку пропускает.
  static const String summariesFolder = '$vaultFolder/summaries';

  /// Файл итога периода: свойства (вид, первый и последний день),
  /// заголовок и текст.
  static String buildSummaryFile({
    required String period,
    required String start,
    required String end,
    required String title,
    required String text,
  }) {
    return (StringBuffer()
          ..writeln('---')
          ..writeln('period: $period')
          ..writeln('start: $start')
          ..writeln('end: $end')
          ..writeln('source: captains-journal')
          ..writeln('---')
          ..writeln()
          ..writeln('# $title')
          ..writeln()
          ..writeln(text.trim()))
        .toString();
  }

  /// Полная копия SharedPreferences (записи, корзина, журнал, квесты, настройки).
  static const String backupPath = 'backup/shared_preferences.json';

  static final RegExp _locationPattern = RegExp(
    r'#location:\s*([^\n#]+)',
    caseSensitive: false,
  );

  static String _two(int v) => v.toString().padLeft(2, '0');

  /// Ключ дня по локальной дате записи — как группирует экран записей.
  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  static String _time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  /// Файлы дней: путь в архиве → содержимое. Дни по возрастанию.
  ///
  /// [locations] — локации дней из фактов (ключ дня → текст); если для
  /// дня её нет, берётся `#location:` из текста записей. [summaries] —
  /// «Итог дня» (ключ дня → текст): раздел перед записями.
  static Map<String, String> buildDayFiles(
    List<Note> notes, {
    String notesHeading = 'Записи',
    String summaryHeading = 'Итог дня',
    Map<String, String> locations = const {},
    Map<String, String> summaries = const {},
    ExportLayout layout = ExportLayout.flat,
  }) {
    final byDay = <String, List<Note>>{};
    for (final note in notes) {
      byDay.putIfAbsent(dayKey(note.createdAt), () => []).add(note);
    }
    final days = byDay.keys.toList()..sort();
    if (layout == ExportLayout.byYearMonth) {
      return {
        for (final day in days)
          vaultDayPath(day): buildVaultDayText(day, byDay[day]!),
      };
    }
    return {
      for (final day in days)
        '$vaultFolder/$day.md': buildDayMarkdown(
          day,
          byDay[day]!,
          notesHeading: notesHeading,
          location: locations[day],
          summaryHeading: summaryHeading,
          summary: summaries[day],
        ),
    };
  }

  /// Путь дня в структуре «по годам и месяцам»: `2025/2025.12/01.md`.
  static String vaultDayPath(String day) {
    final year = day.substring(0, 4);
    final month = day.substring(5, 7);
    return '$year/$year.$month/${day.substring(8, 10)}.md';
  }

  /// Файл дня как в хранилище, которое вели вручную: `дд.мм.гг`, затем
  /// записи `ЧЧ:ММ: текст` по времени (как «Копировать день»).
  static String buildVaultDayText(String day, List<Note> notes) {
    final sorted = [...notes]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final out = StringBuffer()
      ..writeln(
        '${day.substring(8, 10)}.${day.substring(5, 7)}.'
        '${day.substring(2, 4)}',
      );
    for (final note in sorted) {
      out.writeln('${_time(note.createdAt)}: ${note.text.trimRight()}');
    }
    return out.toString();
  }

  /// Один файл дня: свойства (frontmatter) и список записей по времени.
  static String buildDayMarkdown(
    String day,
    List<Note> notes, {
    String notesHeading = 'Записи',
    String? location,
    String summaryHeading = 'Итог дня',
    String? summary,
  }) {
    final sorted = [...notes]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    if (location == null) {
      for (final note in sorted) {
        for (final m in _locationPattern.allMatches(note.text)) {
          final value = m.group(1)!.trim();
          if (value.isNotEmpty) location = value;
        }
      }
    }

    final out = StringBuffer()
      ..writeln('---')
      ..writeln('date: $day')
      ..writeln('notes: ${sorted.length}');
    if (location != null) {
      // JSON-строка — корректная строка YAML в двойных кавычках.
      out.writeln('location: ${jsonEncode(location)}');
    }
    out
      ..writeln('source: captains-journal')
      ..writeln('---')
      ..writeln();
    if (summary != null && summary.trim().isNotEmpty) {
      out
        ..writeln('## $summaryHeading')
        ..writeln()
        ..writeln(summary.trim())
        ..writeln();
    }
    out
      ..writeln('## $notesHeading')
      ..writeln();

    for (final note in sorted) {
      final lines = note.text.trimRight().split('\n');
      out.writeln('- ${_time(note.createdAt)} ${lines.first}'.trimRight());
      for (final line in lines.skip(1)) {
        // Продолжение пункта списка — с отступом; пустые строки без пробелов.
        out.writeln(line.trim().isEmpty ? '' : '  $line');
      }
    }
    return out.toString();
  }

  /// ZIP: файлы дней + резервная копия всех данных приложения.
  /// Без [backup] (экспорт за период) — только файлы дней.
  static Uint8List buildZip({
    required List<Note> notes,
    required Map<String, Object?>? backup,
    required DateTime exportedAt,
    String notesHeading = 'Записи',
    String summaryHeading = 'Итог дня',
    Map<String, String> locations = const {},
    Map<String, String> summaries = const {},
    Map<String, String> summaryFiles = const {},
    ExportLayout layout = ExportLayout.flat,
    String? password,
  }) {
    final archive = Archive();
    // Итоги периодов: путь → содержимое (см. [buildSummaryFile]).
    summaryFiles.forEach((path, content) {
      archive.addFile(ArchiveFile.string(path, content));
    });
    buildDayFiles(
      notes,
      notesHeading: notesHeading,
      summaryHeading: summaryHeading,
      locations: locations,
      summaries: summaries,
      layout: layout,
    ).forEach((path, content) {
      archive.addFile(ArchiveFile.string(path, content));
    });
    if (backup != null) {
      final backupJson = const JsonEncoder.withIndent('  ').convert({
        'format': 'captains-journal-shared-preferences',
        'version': 1,
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        'data': backup,
      });
      archive.addFile(ArchiveFile.string(backupPath, backupJson));
    }
    final pw = (password == null || password.isEmpty) ? null : password;
    return ZipEncoder(password: pw).encodeBytes(archive);
  }

  /// Имя файла архива: captains-journal-export-ГГГГ-ММ-ДД.zip (дата
  /// экспорта); за период — его обозначение: `…-2025-03.zip`.
  static String zipFileName(DateTime now, {String? periodSuffix}) =>
      'captains-journal-export-${periodSuffix ?? dayKey(now)}.zip';
}

/// Выбранная структура папок (`export_layout`), по умолчанию — одна папка.
const String exportLayoutKey = 'export_layout';

Future<ExportLayout> loadExportLayout() async {
  final prefs = await SharedPreferences.getInstance();
  final name = prefs.getString(exportLayoutKey);
  for (final l in ExportLayout.values) {
    if (l.name == name) return l;
  }
  return ExportLayout.flat;
}

Future<void> saveExportLayout(ExportLayout layout) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(exportLayoutKey, layout.name);
}
