// lib/features/system_log/data/system_log_store.dart
//
// Системный журнал: итоги служебных операций приложения — импорта,
// а в будущем и других (экспорт, анализ ИИ). В отличие от «Истории»
// (действия с записями) и журнала отладки (ошибки), здесь — отчёты:
// что сделано, сколько, за какие даты. Текст записей сюда не пишется,
// только числа, даты и состояния.
//
// Хранится в таблице `records` (коллекция `system_log_json`), попадает
// в резервную копию. Новые сверху, не больше [maxEntries].

import 'package:flutter/foundation.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';

/// Виды событий.
abstract final class SystemEventKind {
  /// Импорт записей текстом; данные — [ImportReport.toJson].
  static const String textImport = 'text_import';

  /// Импорт из ZIP ([ImportReport.toJson]).
  static const String zipImport = 'zip_import';

  /// Восстановление из полной копии: раздел → сколько добавлено.
  static const String backupRestore = 'backup_restore';

  /// Проверка базы нашла проблемы: `{problems: число}`.
  static const String integrityCheck = 'integrity_check';
}

class SystemEvent {
  const SystemEvent({
    required this.id,
    required this.kind,
    required this.at,
    required this.data,
  });

  final String id;

  /// [SystemEventKind].
  final String kind;

  /// Когда (местное время).
  final DateTime at;

  /// Отчёт; формат зависит от вида.
  final Map<String, Object?> data;

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind,
    'at_utc': at.toUtc().toIso8601String(),
    'data': data,
  };

  factory SystemEvent.fromJson(Map<String, dynamic> json) => SystemEvent(
    id: json['id'] as String,
    kind: json['kind'] as String,
    at: DateTime.parse(json['at_utc'] as String).toLocal(),
    data: Map<String, Object?>.from(json['data'] as Map),
  );
}

class SystemLogStore extends ChangeNotifier {
  SystemLogStore({
    JsonListStore<SystemEvent>? storage,
    DateTime Function()? clock,
  }) : _storage = storage ?? defaultStorage,
       _clock = clock ?? DateTime.now;

  static const int maxEntries = 500;

  static final JsonListStore<SystemEvent> defaultStorage = DbListStore(
    key: 'system_log_json',
    fromJson: SystemEvent.fromJson,
    toJson: (e) => e.toJson(),
  );

  final JsonListStore<SystemEvent> _storage;
  final DateTime Function() _clock;
  final List<SystemEvent> _events = [];

  /// События, новые сверху.
  List<SystemEvent> get events => List.unmodifiable(_events);

  Future<void> load() async {
    final saved = await _storage.load();
    _events
      ..clear()
      ..addAll(saved ?? const []);
    notifyListeners();
  }

  /// Добавляет событие в начало и сохраняет.
  Future<SystemEvent> add(String kind, Map<String, Object?> data) async {
    final now = _clock();
    final event = SystemEvent(
      id: now.microsecondsSinceEpoch.toString(),
      kind: kind,
      at: now,
      data: data,
    );
    _events.insert(0, event);
    if (_events.length > maxEntries) {
      _events.removeRange(maxEntries, _events.length);
    }
    notifyListeners();
    await _storage.save(_events);
    return event;
  }
}
