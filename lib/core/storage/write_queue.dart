// lib/core/storage/write_queue.dart
//
// Очередь записей хранилища: записи идут строго по порядку, одна за
// другой, и их можно дождаться ([idle]). Хранилища меняют данные сразу
// в памяти, а запись ставят в очередь — так более поздняя запись
// никогда не обгонит раннюю, а тесты (и восстановление копии) могут
// дождаться, пока всё сохранится.
//
// Пустая очередь не держит готового Future: первая запись начинается
// сразу, в той зоне, где её поставили (в тестах важно — у тестов своё
// «ненастоящее» время).

import 'package:flutter_test_logger/core/debug/debug_log.dart';

class WriteQueue {
  /// Последняя поставленная запись; null — очередь пуста.
  Future<void>? _tail;

  /// Ставит запись в конец очереди. Ошибка одной записи не останавливает
  /// следующие — она пишется в системный журнал.
  void add(Future<void> Function() write) {
    final previous = _tail;
    final next = previous == null
        ? _run(write)
        : previous.then((_) => _run(write));
    _tail = next;
    next.whenComplete(() {
      if (identical(_tail, next)) _tail = null;
    });
  }

  Future<void> _run(Future<void> Function() write) async {
    try {
      await write();
    } catch (error, stack) {
      DebugLog.instance.error('Не удалось сохранить данные', error, stack);
    }
  }

  /// Завершается, когда закончены все записи, поставленные до вызова.
  Future<void> get idle => _tail ?? Future<void>.value();
}
