import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/review/data/week_review.dart';

Note _note(DateTime at) => Note(text: 'x', createdAt: at);

Quest _quest(
  String id, {
  DateTime? due,
  bool done = false,
  DateTime? completedAt,
}) => Quest(
  id: id,
  title: id,
  folderId: 'f',
  dueDate: due,
  isCompleted: done,
  completedAt: completedAt,
  createdAt: DateTime(2026, 1, 1),
);

FlowItem _item(String day, {bool done = false}) => FlowItem(
  id: '$day$done',
  day: day,
  title: 't',
  done: done,
  createdAt: DateTime(2026, 1, 1),
);

void main() {
  test('понедельник недели', () {
    // 2026-12-06 — воскресенье.
    expect(weekStartOf(DateTime(2026, 12, 6)), DateTime(2026, 11, 30));
    expect(weekStartOf(DateTime(2026, 11, 30)), DateTime(2026, 11, 30));
  });

  test('числа недели и сравнение с прошлой', () {
    final today = DateTime(2026, 12, 9, 12); // среда
    final review = WeekReview.compute(
      start: DateTime(2026, 12, 8),
      today: today,
      notes: [
        _note(DateTime(2026, 12, 7, 9)),
        _note(DateTime(2026, 12, 8, 9)),
        _note(DateTime(2026, 12, 1, 9)), // прошлая неделя
      ],
      quests: [
        _quest('done', done: true, completedAt: DateTime(2026, 12, 8, 10)),
        _quest('missed', due: DateTime(2026, 12, 8)),
        _quest('future', due: DateTime(2026, 12, 12)), // срок не наступил
      ],
      flow: [
        _item('2026-12-07', done: true),
        _item('2026-12-08'),
        _item('2026-11-30', done: true),
      ],
      isDone: (i) => i.done,
    );
    expect(review.start, DateTime(2026, 12, 7));
    expect(review.week.notes, 2);
    expect(review.previous.notes, 1);
    expect(review.week.questsDone, 1);
    expect(review.week.questsMissed, 1);
    expect(review.week.flowDone, 1);
    expect(review.week.flowTotal, 2);
    expect(review.week.flowPercent, 50);
    expect(review.week.activeDays, 2);
    expect(review.previous.flowDone, 1);
    // Активны 7 и 8 декабря; сегодня (9-е) ещё нет — серия 2 дня.
    expect(review.streak, 2);
  });
}
