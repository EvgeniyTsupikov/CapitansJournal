// lib/features/facts/models/summary_period.dart
//
// Периоды итогов: день, неделя (с понедельника), месяц, год. Итог
// хранится как факт о первом дне периода (`yyyy-MM-dd`) своего вида —
// так копия и восстановление фактов покрывают все итоги.

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';

enum SummaryPeriod { day, week, month, year }

extension SummaryPeriodX on SummaryPeriod {
  /// Вид факта.
  String get kind => switch (this) {
    SummaryPeriod.day => FactKind.summary,
    SummaryPeriod.week => FactKind.weekSummary,
    SummaryPeriod.month => FactKind.monthSummary,
    SummaryPeriod.year => FactKind.yearSummary,
  };

  /// Первый день периода, в который попадает [date].
  DateTime start(DateTime date) => switch (this) {
    SummaryPeriod.day => DateTime(date.year, date.month, date.day),
    SummaryPeriod.week => DateTime(
      date.year,
      date.month,
      date.day - (date.weekday - DateTime.monday),
    ),
    SummaryPeriod.month => DateTime(date.year, date.month),
    SummaryPeriod.year => DateTime(date.year),
  };

  /// Первый день следующего периода.
  DateTime end(DateTime start) => switch (this) {
    SummaryPeriod.day => DateTime(start.year, start.month, start.day + 1),
    SummaryPeriod.week => DateTime(start.year, start.month, start.day + 7),
    SummaryPeriod.month => DateTime(start.year, start.month + 1),
    SummaryPeriod.year => DateTime(start.year + 1),
  };

  /// Последний день периода.
  DateTime last(DateTime start) {
    final e = end(start);
    return DateTime(e.year, e.month, e.day - 1);
  }

  bool contains(DateTime start, DateTime date) =>
      !date.isBefore(start) && date.isBefore(end(start));

  /// Ключ периода — первый день `yyyy-MM-dd`.
  String key(DateTime date) => dayKey(start(date));

  /// Период по виду факта; null — не итог.
  static SummaryPeriod? ofKind(String kind) {
    for (final p in SummaryPeriod.values) {
      if (p.kind == kind) return p;
    }
    return null;
  }
}

/// Номер недели ISO 8601 (неделя с четвергом года).
int isoWeekNumber(DateTime date) {
  final thursday = DateTime(
    date.year,
    date.month,
    date.day - date.weekday + DateTime.thursday,
  );
  final firstThursdayYearStart = DateTime(thursday.year);
  final dayOfYear = DateTime(
    thursday.year,
    thursday.month,
    thursday.day,
  ).difference(firstThursdayYearStart).inDays;
  return dayOfYear ~/ 7 + 1;
}
