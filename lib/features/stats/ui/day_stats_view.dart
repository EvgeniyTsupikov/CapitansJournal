// lib/features/stats/ui/day_stats_view.dart
//
// Статистика по дням: серия, лучшая серия, доля за 30 дней и полоса
// «дни с отметкой» за последний месяц.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/stats/data/day_stats.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class DayStatsView extends StatelessWidget {
  const DayStatsView({super.key, required this.stats, this.unitLabel});

  final DayStats stats;

  /// Что считаем: «выполнено» / «приёмов» (подпись у числа дней).
  final String? unitLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = Theme.of(context).colorScheme.primary;
    Widget fact(String label, String value, Key key) => Column(
      children: [
        Text(
          value,
          key: key,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            fact(
              l10n.statsStreak,
              '${stats.currentStreak}',
              const Key('stats_streak'),
            ),
            fact(
              l10n.statsBestStreak,
              '${stats.longestStreak}',
              const Key('stats_best'),
            ),
            fact(
              stats.percent == null ? l10n.statsDays : l10n.statsPercent,
              stats.percent == null
                  ? '${stats.activeInWindow}'
                  : '${stats.percent}%',
              const Key('stats_percent'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(l10n.statsLastDays(stats.window.length)),
        const SizedBox(height: 6),
        Row(
          key: const Key('stats_strip'),
          children: [
            for (final w in stats.window)
              Expanded(
                child: Container(
                  height: 28,
                  margin: const EdgeInsets.symmetric(horizontal: 0.5),
                  decoration: BoxDecoration(
                    color: w.active ? color : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
