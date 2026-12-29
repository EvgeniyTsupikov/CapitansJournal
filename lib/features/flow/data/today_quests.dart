// lib/features/flow/data/today_quests.dart
//
// «Сегодня» в «Потоке»: активные квесты со сроком не позже сегодняшнего
// дня, которых ещё нет среди пунктов сегодняшнего плана (чтобы не было
// дублей). Просроченные — сначала самые давние.

import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';

class TodayQuests {
  const TodayQuests({
    required this.overdue,
    required this.dueToday,
    this.subtasks = const [],
  });

  final List<Quest> overdue;
  final List<Quest> dueToday;

  /// Подзадачи со сроком не позже сегодняшнего дня (у невыполненных
  /// квестов), с их квестом; самые давние первыми.
  final List<({Quest quest, QuestChecklistItem item})> subtasks;

  bool get isEmpty => overdue.isEmpty && dueToday.isEmpty && subtasks.isEmpty;

  /// [planned] — id квестов, уже стоящих в плане дня.
  factory TodayQuests.of(
    Iterable<Quest> quests,
    DateTime today, {
    Set<String> planned = const {},
  }) {
    final start = DateTime(today.year, today.month, today.day);
    final overdue = <Quest>[];
    final dueToday = <Quest>[];
    final subtasks = <({Quest quest, QuestChecklistItem item})>[];
    for (final q in quests) {
      if (!q.isCompleted) {
        for (final c in q.checklist) {
          final d = c.dueDate;
          if (!c.isCompleted && d != null && !d.isAfter(start)) {
            subtasks.add((quest: q, item: c));
          }
        }
      }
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
    subtasks.sort((a, b) => a.item.dueDate!.compareTo(b.item.dueDate!));
    return TodayQuests(
      overdue: overdue,
      dueToday: dueToday,
      subtasks: subtasks,
    );
  }
}
