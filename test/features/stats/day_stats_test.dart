// Статистика по дням: серии, доля, окно.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/features/stats/data/day_stats.dart';
import 'package:flutter_test_logger/features/stats/ui/routine_stats_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/localized_app.dart';
import '../../helpers/routine_stores.dart';

void main() {
  final today = DateTime(2026, 12, 13);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('серия считается до сегодня или до вчера', () {
    final s = computeDayStats(
      active: {'2026-12-13', '2026-12-12', '2026-12-11', '2026-12-05'},
      today: today,
    );
    expect(s.currentStreak, 3);
    expect(s.longestStreak, 3);
    final yesterday = computeDayStats(
      active: {'2026-12-12', '2026-12-11'},
      today: today,
    );
    expect(yesterday.currentStreak, 2);
    final broken = computeDayStats(active: {'2026-12-10'}, today: today);
    expect(broken.currentStreak, 0);
  });

  test('лучшая серия — в любом месте', () {
    final s = computeDayStats(
      active: {
        '2026-11-01',
        '2026-11-02',
        '2026-11-03',
        '2026-11-04',
        '2026-12-13',
      },
      today: today,
    );
    expect(s.longestStreak, 4);
    expect(s.currentStreak, 1);
  });

  test('доля: выполнено от запланированного за 30 дней', () {
    final s = computeDayStats(
      active: {'2026-12-12', '2026-12-13'},
      planned: {'2026-12-10', '2026-12-11', '2026-12-12', '2026-12-13'},
      today: today,
    );
    expect(s.activeInWindow, 2);
    expect(s.plannedInWindow, 4);
    expect(s.percent, 50);
    expect(s.window, hasLength(30));
    expect(s.window.last, (day: '2026-12-13', active: true));
  });

  test('без плана процента нет', () {
    expect(
      computeDayStats(active: {'2026-12-13'}, today: today).percent,
      isNull,
    );
  });

  testWidgets('страница статистики рутины', (tester) async {
    final flow = prefsFlowStore();
    await tester.runAsync(() => flow.load());
    final routine = Routine(
      id: 'r',
      title: 'Зарядка',
      createdAt: DateTime(2026),
    );
    final items = [
      for (final (day, done) in [
        ('2026-12-12', true),
        ('2026-12-13', true),
        ('2026-12-11', false),
      ])
        FlowItem(
          id: day,
          day: day,
          title: 'Зарядка',
          routineId: 'r',
          done: done,
          createdAt: DateTime(2026),
        ),
    ];
    for (final i in items) {
      flow.addRoutine(i.day, routine);
    }
    for (final i in flow.items) {
      if (i.day != '2026-12-11') flow.toggle(i.id);
    }
    await tester.runAsync(flow.flush);
    await tester.pumpWidget(
      localizedApp(
        RoutineStatsPage(routine: routine, flow: flow, now: () => today),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stats_streak')), findsOneWidget);
    expect(
      (tester.widget(find.byKey(const Key('stats_streak'))) as Text).data,
      '2',
    );
    expect(
      (tester.widget(find.byKey(const Key('stats_percent'))) as Text).data,
      '67%',
    );
  });
}
