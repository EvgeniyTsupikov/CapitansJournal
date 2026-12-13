// Фильтр и поиск в логах действий.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/history/models/action_log.dart';
import 'package:flutter_test_logger/features/history/ui/logs_page.dart';

ActionLog log(String id, String action, String text, {String? kind}) =>
    ActionLog(
      id: id,
      action: action,
      noteText: text,
      timestamp: DateTime(2026),
      metadata: kind == null ? null : {'kind': kind},
    );

void main() {
  final logs = [
    log('1', 'create', 'Купить молоко', kind: 'quest'),
    log('2', 'delete', 'Купить хлеб'),
    log('3', 'complete', 'Зарядка', kind: 'routine'),
  ];
  List<String> ids(List<ActionLog> l) => [for (final e in l) e.id];

  test('без условий — все', () {
    expect(ids(filterLogs(logs)), ['1', '2', '3']);
  });
  test('по действию и виду', () {
    expect(ids(filterLogs(logs, action: 'delete')), ['2']);
    expect(ids(filterLogs(logs, kind: 'note')), ['2']);
    expect(ids(filterLogs(logs, kind: 'routine')), ['3']);
  });
  test('по тексту: все слова, без учёта регистра', () {
    expect(ids(filterLogs(logs, query: 'КУПИТЬ')), ['1', '2']);
    expect(ids(filterLogs(logs, query: 'купить молоко')), ['1']);
  });
  test('условия складываются', () {
    expect(ids(filterLogs(logs, kind: 'quest', query: 'хлеб')), isEmpty);
  });
}
