import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/flow/data/today_quests.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';

Quest _q(String id, DateTime? due, {bool done = false}) => Quest(
  id: id,
  title: id,
  folderId: 'f',
  dueDate: due,
  isCompleted: done,
  createdAt: DateTime(2026, 1, 1),
);

void main() {
  final today = DateTime(2026, 12, 6, 15);

  test('просроченные — давние первыми; срок сегодня отдельно', () {
    final t = TodayQuests.of([
      _q('b', DateTime(2026, 12, 3)),
      _q('a', DateTime(2026, 12, 1)),
      _q('now', DateTime(2026, 12, 6)),
      _q('later', DateTime(2026, 12, 7)),
      _q('none', null),
    ], today);
    expect(t.overdue.map((q) => q.id), ['a', 'b']);
    expect(t.dueToday.map((q) => q.id), ['now']);
  });

  test('выполненные и уже стоящие в плане не показываются', () {
    final t = TodayQuests.of(
      [
        _q('done', DateTime(2026, 12, 1), done: true),
        _q('planned', DateTime(2026, 12, 6)),
        _q('open', DateTime(2026, 12, 6)),
      ],
      today,
      planned: {'planned'},
    );
    expect(t.overdue, isEmpty);
    expect(t.dueToday.map((q) => q.id), ['open']);
  });
}
