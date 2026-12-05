// lib/core/debug/debug_log.dart
//
// Журнал отладки: ошибки приложения, ошибки хранилища, итог переноса
// в SQLite, сведения о запуске. Хранится в файле на телефоне (последние
// [maxLines] строк) и открывается в Настройки → «Для разработчиков».
// Текст записей пользователя сюда не пишется.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

enum DebugLevel { info, warning, error }

class DebugLogEntry {
  const DebugLogEntry(this.time, this.level, this.message);

  final DateTime time;
  final DebugLevel level;
  final String message;

  static String _two(int v) => v.toString().padLeft(2, '0');

  String get levelLabel => switch (level) {
        DebugLevel.info => 'INFO',
        DebugLevel.warning => 'WARN',
        DebugLevel.error => 'ERROR',
      };

  /// Одна строка файла: `2026-12-04 04:30:12 [INFO] текст`
  /// (переводы строк в тексте заменяются на ` ⏎ `).
  String toLine() {
    final t = time;
    final stamp = '${t.year}-${_two(t.month)}-${_two(t.day)} '
        '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}';
    return '$stamp [$levelLabel] ${message.replaceAll('\n', ' ⏎ ')}';
  }

  static final RegExp _linePattern = RegExp(
    r'^(\d{4})-(\d\d)-(\d\d) (\d\d):(\d\d):(\d\d) \[(INFO|WARN|ERROR)\] (.*)$',
  );

  static DebugLogEntry? fromLine(String line) {
    final m = _linePattern.firstMatch(line);
    if (m == null) return null;
    int g(int i) => int.parse(m.group(i)!);
    final level = switch (m.group(7)) {
      'WARN' => DebugLevel.warning,
      'ERROR' => DebugLevel.error,
      _ => DebugLevel.info,
    };
    return DebugLogEntry(
      DateTime(g(1), g(2), g(3), g(4), g(5), g(6)),
      level,
      m.group(8)!,
    );
  }
}

class DebugLog {
  DebugLog({Future<File?> Function()? openFile})
      : _openFile = openFile ?? _defaultFile;

  /// Общий журнал приложения.
  static DebugLog instance = DebugLog();

  static const int maxLines = 500;
  static const String fileName = 'debug_log.txt';

  final Future<File?> Function() _openFile;
  final List<DebugLogEntry> _entries = [];
  Future<void>? _loaded;
  Future<void> _writes = Future.value();
  File? _file;

  static Future<File?> _defaultFile() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/$fileName');
  }

  /// Записи, старые сверху.
  Future<List<DebugLogEntry>> entries() async {
    await _load();
    return List.unmodifiable(_entries);
  }

  void info(String message) => add(DebugLevel.info, message);
  void warning(String message) => add(DebugLevel.warning, message);

  void error(String message, [Object? error, StackTrace? stack]) {
    final buffer = StringBuffer(message);
    if (error != null) buffer.write(': $error');
    if (stack != null) {
      // Первые строки стека — обычно этого хватает, чтобы найти место.
      final top = stack.toString().split('\n').where((l) => l.trim().isNotEmpty).take(6);
      buffer.write('\n${top.join('\n')}');
    }
    add(DebugLevel.error, buffer.toString());
  }

  void add(DebugLevel level, String message) {
    final entry = DebugLogEntry(DateTime.now(), level, message);
    debugPrint(entry.toLine());
    _writes = _writes.then((_) async {
      await _load();
      _entries.add(entry);
      final overflow = _entries.length - maxLines;
      if (overflow > 0) {
        _entries.removeRange(0, overflow);
        await _rewrite();
      } else {
        await _append(entry);
      }
    }).catchError((_) {});
  }

  /// Дождаться, пока всё записано (для тестов и перед «Поделиться»).
  Future<void> flush() => _writes;

  Future<void> clear() async {
    await flush();
    await _load();
    _entries.clear();
    await _rewrite();
  }

  /// Весь журнал одним текстом.
  Future<String> asText() async {
    await flush();
    final list = await entries();
    return list.map((e) => e.toLine()).join('\n');
  }

  /// Файл журнала (null — нет доступа к файлам).
  Future<File?> file() async {
    await flush();
    await _load();
    return _file;
  }

  Future<void> _load() => _loaded ??= () async {
        try {
          final file = await _openFile();
          _file = file;
          if (file == null || !await file.exists()) return;
          final lines = await file.readAsLines();
          final parsed = lines.map(DebugLogEntry.fromLine).whereType<DebugLogEntry>().toList();
          _entries.insertAll(0, parsed.length > maxLines
              ? parsed.sublist(parsed.length - maxLines)
              : parsed);
        } catch (_) {
          // Нет доступа к файлам (например, в тестах) — журнал только в памяти.
          _file = null;
        }
      }();

  Future<void> _append(DebugLogEntry entry) async {
    final file = _file;
    if (file == null) return;
    try {
      await file.writeAsString('${entry.toLine()}\n', mode: FileMode.append, flush: true);
    } catch (_) {}
  }

  Future<void> _rewrite() async {
    final file = _file;
    if (file == null) return;
    try {
      final text = _entries.map((e) => '${e.toLine()}\n').join();
      await file.writeAsString(text, flush: true);
    } catch (_) {}
  }
}
