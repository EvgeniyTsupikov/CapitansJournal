// lib/features/history/data/action_log_store.dart
//
// Журнал действий с записями («История»): создание, правка, перенос,
// удаление, восстановление. Новые сверху, не больше [maxEntries].

import 'package:flutter/foundation.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/history/models/action_log.dart';

class ActionLogStore extends ChangeNotifier {
  ActionLogStore({JsonListStore<ActionLog>? storage})
      : _storage = storage ?? defaultStorage;

  static const int maxEntries = 1000;

  static final JsonListStore<ActionLog> defaultStorage = DbListStore(
    key: 'action_logs_json',
    fromJson: ActionLog.fromJson,
    toJson: (log) => log.toJson(),
  );

  final JsonListStore<ActionLog> _storage;
  final List<ActionLog> _logs = [];

  /// Записи журнала, новые сверху. Список живой: экран журнала читает его.
  List<ActionLog> get logs => _logs;

  Future<void> load() async {
    final saved = await _storage.load();
    if (saved == null) return;
    _logs
      ..clear()
      ..addAll(saved);
    notifyListeners();
  }

  /// Добавляет действие в начало журнала и сохраняет.
  void log(String action, String noteText, {Map<String, dynamic>? metadata}) {
    _logs.insert(
      0,
      ActionLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        action: action,
        noteText: noteText,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
    if (_logs.length > maxEntries) {
      _logs.removeRange(maxEntries, _logs.length);
    }
    notifyListeners();
    _storage.save(_logs);
  }
}
