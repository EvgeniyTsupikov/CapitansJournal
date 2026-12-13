// lib/features/import/data/zip_import.dart
//
// Импорт из ZIP, который делает экспорт приложения (или похожего архива):
//   - одна папка: `…/ГГГГ-ММ-ДД.md` — свойства дня (frontmatter), затем
//     записи списком `- ЧЧ:ММ текст`, продолжение — с отступом в 2 пробела;
//   - по годам и месяцам и любые другие `.md`: текст в формате «Импорта
//     текстом» (`дд.мм.гг` или `ДД.ММ.ГГГГ`, затем `ЧЧ:ММ: текст`).
// Полная копия `backup/` и прочие файлы пропускаются. Номера строк
// в предупреждениях — внутри своего файла.

import 'package:archive/archive.dart';
import 'dart:convert';

import 'package:flutter_test_logger/features/export/data/backup_restore.dart';
import 'package:flutter_test_logger/features/import/data/text_import.dart';

/// Архив зашифрован: пароль не задан ([wrong] false) или не подошёл.
class ZipPasswordException extends FormatException {
  const ZipPasswordException({required this.wrong})
    : super('ZIP password required');
  final bool wrong;
}

/// В заголовке записи выставлен бит шифрования (бит 0 общих флагов).
bool _looksEncrypted(List<int> b) =>
    b.length > 8 &&
    b[0] == 0x50 &&
    b[1] == 0x4B &&
    b[2] == 3 &&
    b[3] == 4 &&
    (b[6] & 1) == 1;

class ZipImportResult {
  const ZipImportResult({
    required this.parsed,
    required this.filesRead,
    required this.filesSkipped,
    this.backup,
    this.backupDamaged = false,
  });

  final TextImportResult parsed;

  /// Файлов, в которых нашлись записи.
  final int filesRead;

  /// Остальные файлы: копия, не `.md`, `.md` без записей.
  final int filesSkipped;

  /// Полная копия из архива (`backup/`), если есть.
  final BackupContents? backup;

  /// Копия в архиве есть, но не читается.
  final bool backupDamaged;
}

final RegExp _flatDayPath = RegExp(r'(?:^|/)(\d{4})-(\d{2})-(\d{2})\.md$');
final RegExp _flatEntry = RegExp(r'^- (\d{1,2}):(\d{2})(?: (.*))?$');

/// Разбирает архив; [FormatException], если это не ZIP.
ZipImportResult parseZipImport(List<int> bytes, {String? password}) {
  try {
    return _parseZip(bytes, password);
  } on FormatException {
    rethrow;
  } catch (e) {
    // Ошибки расшифровки всплывают при чтении содержимого записей.
    if (password == null && _looksEncrypted(bytes)) {
      throw const ZipPasswordException(wrong: false);
    }
    if (password != null && '$e'.contains('password')) {
      throw const ZipPasswordException(wrong: true);
    }
    throw FormatException('Not a ZIP archive: $e');
  }
}

ZipImportResult _parseZip(List<int> bytes, String? password) {
  // ZIP начинается с «PK»; без этой проверки декодер молча вернёт пустой
  // архив, и обычный текст выглядел бы как «архив без записей».
  if (bytes.length < 4 || bytes[0] != 0x50 || bytes[1] != 0x4B) {
    throw const FormatException('Not a ZIP archive');
  }
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes, password: password);
  } catch (e) {
    if (password == null && _looksEncrypted(bytes)) {
      throw const ZipPasswordException(wrong: false);
    }
    if (password != null && '$e'.contains('password')) {
      throw const ZipPasswordException(wrong: true);
    }
    throw FormatException('Not a ZIP archive: $e');
  }
  final files = [
    for (final f in archive.files)
      if (f.isFile) f,
  ]..sort((a, b) => a.name.compareTo(b.name));

  final notes = <ImportedNote>[];
  final warnings = <ImportWarning>[];
  var read = 0;
  var skipped = 0;
  for (final file in files) {
    final name = file.name;
    final lower = name.toLowerCase();
    if (!lower.endsWith('.md') ||
        name.startsWith('__MACOSX/') ||
        // Итоги недель, месяцев и лет из экспорта — не записи.
        name.contains('/summaries/') ||
        name.split('/').any((part) => part.startsWith('.'))) {
      skipped++;
      continue;
    }
    final String text;
    try {
      text = utf8.decode(file.content as List<int>, allowMalformed: true);
    } catch (_) {
      skipped++;
      continue;
    }
    final flat = _flatDayPath.firstMatch(name);
    final result = flat != null && text.trimLeft().startsWith('---')
        ? parseObsidianDayFile(
            DateTime(
              int.parse(flat.group(1)!),
              int.parse(flat.group(2)!),
              int.parse(flat.group(3)!),
            ),
            text,
          )
        : parseTextImport(text);
    if (result.notes.isEmpty) {
      skipped++;
      continue;
    }
    read++;
    notes.addAll(result.notes);
    for (final w in result.warnings) {
      warnings.add(ImportWarning(w.line, w.issue, file: name));
    }
  }
  BackupContents? backup;
  var damaged = false;
  try {
    backup = BackupContents.fromZip(archive);
  } on FormatException {
    damaged = true;
  }
  return ZipImportResult(
    parsed: TextImportResult(notes, warnings),
    filesRead: read,
    filesSkipped: skipped,
    backup: backup,
    backupDamaged: damaged,
  );
}

/// Файл дня из папки `CapitansJournal/`: свойства между `---`, заголовок,
/// записи `- ЧЧ:ММ текст`, продолжение записи — с отступом в 2 пробела.
TextImportResult parseObsidianDayFile(DateTime day, String input) {
  final notes = <ImportedNote>[];
  final warnings = <ImportWarning>[];
  final rows = input
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');

  var start = 0;
  if (rows.isNotEmpty && rows.first.trim() == '---') {
    final end = rows.indexWhere((r) => r.trim() == '---', 1);
    start = end < 0 ? rows.length : end + 1;
  }

  // Раздел до записей («## Итог дня» и его текст) — не записи.
  var inSection = false;
  DateTime? at;
  int? noteLine;
  List<String>? lines;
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

  for (var i = start; i < rows.length; i++) {
    final raw = rows[i].replaceAll('﻿', '');
    final number = i + 1;
    final entry = _flatEntry.firstMatch(raw.trimRight());
    if (entry != null) {
      finish();
      final h = int.parse(entry.group(1)!);
      final m = int.parse(entry.group(2)!);
      if (h > 23 || m > 59) {
        warnings.add(ImportWarning(number, ImportIssue.badTime));
        continue;
      }
      at = DateTime(day.year, day.month, day.day, h, m);
      noteLine = number;
      lines = [entry.group(3) ?? ''];
      continue;
    }
    if (lines != null) {
      // Продолжение записи: экспорт добавляет отступ в 2 пробела.
      lines!.add(raw.startsWith('  ') ? raw.substring(2) : raw.trimRight());
      continue;
    }
    final line = raw.trim();
    // До первой записи — заголовок «## Записи» и пустые строки.
    if (line.isEmpty) continue;
    if (line.startsWith('#')) {
      inSection = true;
      continue;
    }
    if (inSection) continue;
    warnings.add(ImportWarning(number, ImportIssue.unrecognized));
  }
  finish();
  return TextImportResult(notes, warnings);
}
