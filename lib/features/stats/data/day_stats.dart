// lib/features/stats/data/day_stats.dart
//
// Подсчёты по дням для рутин и БАДов: серии, доля выполненных дней и
// отметки за последние дни. Дни — строки `yyyy-MM-dd`.

import 'package:flutter_test_logger/core/utils/date_format.dart';

class DayStats {
  const DayStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.activeInWindow,
    required this.plannedInWindow,
    required this.window,
  });

  /// Подряд идущие дни по сегодня; если сегодня ещё нет — считается от
  /// вчера (день не закончился).
  final int currentStreak;
  final int longestStreak;

  /// Дней с отметкой за последние [window.length] дней.
  final int activeInWindow;

  /// Дней, когда это планировалось (null — планов нет, только факты).
  final int? plannedInWindow;

  /// Последние дни по порядку (старые первыми): был ли день активным.
  final List<({String day, bool active})> window;

  /// Доля выполненных от запланированных, 0–100; null — нет плана.
  int? get percent => plannedInWindow == null || plannedInWindow == 0
      ? null
      : (activeInWindow * 100 / plannedInWindow!).round();
}

DateTime _date(String day) => DateTime.parse(day);

/// [active] — дни с отметкой, [planned] — дни, когда планировалось
/// (null — не отслеживается), [today] — «сегодня», [days] — окно.
DayStats computeDayStats({
  required Set<String> active,
  Set<String>? planned,
  required DateTime today,
  int days = 30,
}) {
  final base = DateTime(today.year, today.month, today.day);
  String key(int back) =>
      dayKey(DateTime(base.year, base.month, base.day - back));

  var current = 0;
  var back = active.contains(key(0)) ? 0 : 1;
  while (active.contains(key(back))) {
    current++;
    back++;
  }

  final sorted = active.map(_date).toList()..sort();
  var longest = 0;
  var run = 0;
  DateTime? previous;
  for (final d in sorted) {
    run = previous != null && DateTime(d.year, d.month, d.day - 1) == previous
        ? run + 1
        : 1;
    if (run > longest) longest = run;
    previous = d;
  }

  final window = [
    for (var i = days - 1; i >= 0; i--)
      (day: key(i), active: active.contains(key(i))),
  ];
  final inWindow = {for (final w in window) w.day};
  return DayStats(
    currentStreak: current,
    longestStreak: longest,
    activeInWindow: window.where((w) => w.active).length,
    plannedInWindow: planned == null
        ? null
        : {
            ...planned.where(inWindow.contains),
            ...active.where(inWindow.contains),
          }.length,
    window: window,
  );
}
