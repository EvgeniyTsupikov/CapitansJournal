// lib/features/flow/data/today_quests.dart
//
// «Сегодня» в «Потоке»: активные квесты со сроком не позже сегодняшнего
// дня, которых ещё нет среди пунктов сегодняшнего плана (чтобы не было
// дублей). Просроченные — сначала самые давние.

import 'package:flutter_test_logger/features/quests/models/quest.dart';

class TodayQuests {
  const TodayQuests({required this.overdue, required this.dueToday});

  final List<Quest> overdue;
  final List<Quest> dueToday;

  bool get isEmpty => overdue.isEmpty && dueToday.isEmpty;

  /// [planned] — id квестов, уже стоящих в плане дня.
  factory TodayQuests.of(
    Iterable<Quest> quests,
    DateTime today, {
    Set<String> planned = const {},
  }) {
    final start = DateTime(today.year, today.month, today.day);
    final overdue = <Quest>[];
    final dueToday = <Quest>[];
    for (final q in quests) {
      final due = q.dueDate;
      if (q.isCompleted || due == null || planned.contains(q.id)) continue;
      final day = DateTime(due.year, due.month, due.day);
      if (day.isBefore(start)) {
        overdue.add(q);
      } else if (day == start) {
        dueToday.add(q);
      }
    }
    overdue.sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    return TodayQuests(overdue: overdue, dueToday: dueToday);
  }
}
