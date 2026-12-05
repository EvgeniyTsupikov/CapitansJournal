// lib/features/export/data/markdown_export.dart
//
// Экспорт записей в Markdown для хранилища Obsidian и полная резервная копия.
// Только читает данные; сам архив сохраняет/отправляет вызывающий код.

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';

class MarkdownExport {
  /// Папка с файлами дней внутри архива — её можно целиком положить в хранилище.
  static const String vaultFolder = "Captain's Journal";

  /// Полная копия SharedPreferences (записи, корзина, журнал, квесты, настройки).
  static const String backupPath = 'backup/shared_preferences.json';

  static final RegExp _locationPattern =
      RegExp(r'#location:\s*([^\n#]+)', caseSensitive: false);

  static String _two(int v) => v.toString().padLeft(2, '0');

  /// Ключ дня по локальной дате записи — как группирует экран записей.
  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  static String _time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  /// Файлы дней: путь в архиве → содержимое. Дни по возрастанию.
  ///
  /// [locations] — локации дней из фактов (ключ дня → текст); если для
  /// дня её нет, берётся `#location:` из текста записей.
  static Map<String, String> buildDayFiles(
    List<Note> notes, {
    String notesHeading = 'Записи',
    Map<String, String> locations = const {},
  }) {
    final byDay = <String, List<Note>>{};
    for (final note in notes) {
      byDay.putIfAbsent(dayKey(note.createdAt), () => []).add(note);
    }
    final days = byDay.keys.toList()..sort();
    return {
      for (final day in days)
        '$vaultFolder/$day.md':
            buildDayMarkdown(
              day,
              byDay[day]!,
              notesHeading: notesHeading,
              location: locations[day],
            ),
    };
  }

  /// Один файл дня: свойства (frontmatter) и список записей по времени.
  static String buildDayMarkdown(
    String day,
    List<Note> notes, {
    String notesHeading = 'Записи',
    String? location,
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
      ..writeln()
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
  static Uint8List buildZip({
    required List<Note> notes,
    required Map<String, Object?> backup,
    required DateTime exportedAt,
    String notesHeading = 'Записи',
    Map<String, String> locations = const {},
  }) {
    final archive = Archive();
    buildDayFiles(notes, notesHeading: notesHeading, locations: locations)
        .forEach((path, content) {
      archive.addFile(ArchiveFile.string(path, content));
    });
    final backupJson = const JsonEncoder.withIndent('  ').convert({
      'format': 'captains-journal-shared-preferences',
      'version': 1,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'data': backup,
    });
    archive.addFile(ArchiveFile.string(backupPath, backupJson));
    return ZipEncoder().encodeBytes(archive);
  }

  /// Имя файла архива: captains-journal-export-ГГГГ-ММ-ДД.zip
  static String zipFileName(DateTime now) =>
      'captains-journal-export-${dayKey(now)}.zip';
}
