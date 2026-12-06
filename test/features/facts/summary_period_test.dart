// test/features/facts/summary_period_test.dart
//
// Периоды итогов: неделя с понедельника, месяц, год; номер недели ISO;
// итоги недели, месяца и года хранятся отдельно от итога дня.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
import 'package:flutter_test_logger/features/facts/models/summary_period.dart';

void main() {
  test('period bounds', () {
    final sunday = DateTime(2026, 12, 6, 23, 59);
    expect(SummaryPeriod.week.start(sunday), DateTime(2026, 11, 30));
    expect(
      SummaryPeriod.week.last(DateTime(2026, 11, 30)),
      DateTime(2026, 12, 6),
    );
    expect(SummaryPeriod.week.key(DateTime(2026, 12, 7)), '2026-12-07');
    expect(SummaryPeriod.month.start(sunday), DateTime(2026, 12));
    expect(SummaryPeriod.month.last(DateTime(2026, 2)), DateTime(2026, 2, 28));
    expect(SummaryPeriod.year.last(DateTime(2026)), DateTime(2026, 12, 31));
    expect(SummaryPeriod.day.contains(DateTime(2026, 12, 6), sunday), isTrue);
    expect(
      SummaryPeriod.week.contains(
        DateTime(2026, 11, 30),
        DateTime(2026, 12, 7),
      ),
      isFalse,
    );
    expect(SummaryPeriodX.ofKind(FactKind.monthSummary), SummaryPeriod.month);
    expect(SummaryPeriodX.ofKind(FactKind.location), isNull);
  });

  test('ISO week numbers', () {
    expect(isoWeekNumber(DateTime(2026, 1, 1)), 1);
    expect(isoWeekNumber(DateTime(2026, 12, 6)), 49);
    expect(isoWeekNumber(DateTime(2026, 12, 31)), 53);
    expect(isoWeekNumber(DateTime(2027, 1, 3)), 53);
    expect(isoWeekNumber(DateTime(2027, 1, 4)), 1);
    expect(isoWeekNumber(DateTime(2025, 12, 29)), 1);
  });

  test('week, month and year summaries are separate from the day', () async {
    SharedPreferences.setMockInitialValues({});
    final facts = FactsStore(clock: () => DateTime.utc(2026, 12, 6));
    await facts.setDaySummary('2026-12-01', 'День');
    await facts.setSummary(FactKind.weekSummary, '2026-11-30', 'Неделя');
    await facts.setSummary(FactKind.monthSummary, '2026-12-01', 'Месяц');
    await facts.setSummary(FactKind.yearSummary, '2026-01-01', 'Год');
    expect(facts.daySummary('2026-12-01'), 'День');
    expect(facts.summaryOf(FactKind.monthSummary, '2026-12-01'), 'Месяц');
    expect(facts.summaries(FactKind.weekSummary), {'2026-11-30': 'Неделя'});
    expect(facts.summaries(FactKind.summary), {'2026-12-01': 'День'});

    final loaded = FactsStore();
    await loaded.load();
    expect(loaded.summaries(FactKind.yearSummary), {'2026-01-01': 'Год'});
  });
}
