// lib/features/export/data/auto_backup.dart
//
// Автокопия раз в неделю: при запуске, если включена и прошло 7 дней,
// в выбранную папку пишется ZIP с полной копией данных (тот же формат,
// что у экспорта, — восстанавливается там же). Хранятся последние
// [keep] копий, старые удаляются. Если выбранная папка недоступна
// (на Android 11+ запись вне папки приложения часто запрещена), копия
// пишется в папку приложения и об этом сообщается в результате.
// Текст записей нигде, кроме самого файла копии, не появляется.

import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/export/data/backup_data.dart';
import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

/// Итог попытки автокопии.
enum AutoBackupStatus { skipped, saved, savedInFallback, failed }

class AutoBackupResult {
  const AutoBackupResult(this.status, {this.path});

  final AutoBackupStatus status;
  final String? path;
}

class AutoBackup {
  AutoBackup({
    DateTime Function()? clock,
    Future<Directory> Function()? fallbackDirectory,
  }) : _clock = clock ?? DateTime.now,
       _fallbackDirectory = fallbackDirectory ?? _defaultFallback;

  static const String enabledKey = 'auto_backup_enabled';
  static const String directoryKey = 'auto_backup_dir';
  static const String lastKey = 'auto_backup_last';

  /// Сколько последних копий хранить.
  static const int keep = 4;

  /// Как часто делать копию.
  static const Duration interval = Duration(days: 7);

  static const String filePrefix = 'captains-journal-auto-';

  final DateTime Function() _clock;
  final Future<Directory> Function() _fallbackDirectory;

  static Future<Directory> _defaultFallback() async {
    final base =
        await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    return Directory('${base.path}/backups');
  }

  static Future<bool> isEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(enabledKey) ?? false;

  static Future<void> setEnabled(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(enabledKey, value);

  static Future<String?> chosenDirectory() async =>
      (await SharedPreferences.getInstance()).getString(directoryKey);

  static Future<void> setDirectory(String? path) async {
    final prefs = await SharedPreferences.getInstance();
    if (path == null) {
      await prefs.remove(directoryKey);
    } else {
      await prefs.setString(directoryKey, path);
    }
  }

  static Future<DateTime?> lastBackup() async {
    final text = (await SharedPreferences.getInstance()).getString(lastKey);
    return text == null ? null : DateTime.tryParse(text);
  }

  /// Пора ли делать копию: включено и прошло [interval] с прошлой.
  Future<bool> isDue() async {
    if (!await isEnabled()) return false;
    final last = await lastBackup();
    return last == null || _clock().difference(last) >= interval;
  }

  /// Делает копию, если [isDue] (или всегда при [force]).
  Future<AutoBackupResult> runIfDue({
    required List<Note> notes,
    bool force = false,
  }) async {
    if (!force && !await isDue()) {
      return const AutoBackupResult(AutoBackupStatus.skipped);
    }
    try {
      final now = _clock();
      final backup = await collectBackup(notes);
      final bytes = MarkdownExport.buildZip(
        notes: const [],
        backup: backup,
        exportedAt: now,
      );
      final name = '$filePrefix${dayKey(now)}.zip';
      final chosen = await chosenDirectory();
      var inFallback = false;
      Directory target;
      File? file;
      if (chosen != null) {
        try {
          target = Directory(chosen);
          await target.create(recursive: true);
          file = await _write(target, name, bytes);
        } catch (error) {
          DebugLog.instance.error(
            'Автокопия: выбранная папка недоступна',
            error,
            StackTrace.current,
          );
        }
      }
      if (file == null) {
        inFallback = chosen != null;
        target = await _fallbackDirectory();
        await target.create(recursive: true);
        file = await _write(target, name, bytes);
      }
      await prune(file.parent);
      await (await SharedPreferences.getInstance()).setString(
        lastKey,
        now.toIso8601String(),
      );
      return AutoBackupResult(
        inFallback ? AutoBackupStatus.savedInFallback : AutoBackupStatus.saved,
        path: file.path,
      );
    } catch (error, stack) {
      DebugLog.instance.error('Автокопия: не удалось сохранить', error, stack);
      return const AutoBackupResult(AutoBackupStatus.failed);
    }
  }

  /// Пишет через временный файл: оборванная запись не заменит хорошую копию.
  Future<File> _write(Directory dir, String name, Uint8List bytes) async {
    final tmp = File('${dir.path}/$name.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    return tmp.rename('${dir.path}/$name');
  }

  /// Оставляет [keep] последних копий (по имени: в нём дата).
  static Future<void> prune(Directory dir) async {
    final files = <File>[
      await for (final entity in dir.list())
        if (entity is File &&
            entity.uri.pathSegments.last.startsWith(filePrefix) &&
            entity.path.endsWith('.zip'))
          entity,
    ]..sort((a, b) => b.path.compareTo(a.path));
    for (final old in files.skip(keep)) {
      try {
        await old.delete();
      } catch (_) {
        // Не удалилась — останется до следующего раза.
      }
    }
  }
}
