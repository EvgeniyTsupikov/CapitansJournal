// lib/features/review/data/week_review.dart
//
// Недельный обзор: за неделю (с понедельника) — записи, выполненные и
// пропущенные квесты, выполнение плана «Потока», активные дни и серия;
// и то же за прошлую неделю для сравнения. Только числа, без текста
// записей.

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/stats/data/day_stats.dart';

/// Понедельник недели, в которую попадает [day].
DateTime weekStartOf(DateTime day) =>
    DateTime(day.year, day.month, day.day - (day.weekday - 1));

class WeekNumbers {
  const WeekNumbers({
    required this.notes,
    required this.questsDone,
    required this.questsMissed,
    required this.flowDone,
    required this.flowTotal,
    required this.activeDays,
  });

  final int notes;
  final int questsDone;

  /// Не выполнено, срок прошёл внутри этой недели.
  final int questsMissed;
  final int flowDone;
  final int flowTotal;

  /// Дней недели, когда была запись или отметка в «Потоке».
  final int activeDays;

  /// Доля выполненного плана, 0–100; null — план пуст.
  int? get flowPercent =>
      flowTotal == 0 ? null : (flowDone * 100 / flowTotal).round();
}

class WeekReview {
  const WeekReview({
    required this.start,
    required this.week,
    required this.previous,
    required this.streak,
  });

  final DateTime start;
  final WeekNumbers week;
  final WeekNumbers previous;

  /// Дней подряд с активностью на конец недели (или по сегодня).
  final int streak;

  DateTime get end => DateTime(start.year, start.month, start.day + 6);

  factory WeekReview.compute({
    required DateTime start,
    required DateTime today,
    required Iterable<Note> notes,
    required Iterable<Quest> quests,
    required Iterable<FlowItem> flow,
    required bool Function(FlowItem) isDone,
  }) {
    final monday = weekStartOf(start);
    final todayDay = DateTime(today.year, today.month, today.day);
    final activeAll = <String>{
      for (final n in notes) dayKey(n.createdAt),
      for (final i in flow)
        if (isDone(i)) i.day,
    };
    WeekNumbers numbers(DateTime from) {
      final days = [
        for (var i = 0; i < 7; i++)
          DateTime(from.year, from.month, from.day + i),
      ];
      final keys = {for (final d in days) dayKey(d)};
      final inWeek = [
        for (final n in notes)
          if (keys.contains(dayKey(n.createdAt))) n,
      ];
      final done = quests.where((q) {
        final at = q.completedAt;
        return q.isCompleted && at != null && keys.contains(dayKey(at));
      }).length;
      final missed = quests.where((q) {
        final due = q.dueDate;
        if (q.isCompleted || due == null) return false;
        final d = DateTime(due.year, due.month, due.day);
        return keys.contains(dayKey(d)) && d.isBefore(todayDay);
      }).length;
      final items = [
        for (final i in flow)
          if (keys.contains(i.day)) i,
      ];
      return WeekNumbers(
        notes: inWeek.length,
        questsDone: done,
        questsMissed: missed,
        flowDone: items.where(isDone).length,
        flowTotal: items.length,
        activeDays: keys.where(activeAll.contains).length,
      );
    }

    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    final streakDay = sunday.isAfter(todayDay) ? todayDay : sunday;
    return WeekReview(
      start: monday,
      week: numbers(monday),
      previous: numbers(DateTime(monday.year, monday.month, monday.day - 7)),
      streak: computeDayStats(
        active: activeAll,
        today: streakDay,
      ).currentStreak,
    );
  }
}
