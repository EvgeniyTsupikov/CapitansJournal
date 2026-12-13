// lib/features/routines/ui/routine_schedule.dart
//
// Расписание рутины: по каким дням недели она сама попадает в «Поток».
// «Каждый день», «По будням» или свои дни («пн, ср, пт»).

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/l10n/app_localizations.dart';

const List<int> everyDay = [1, 2, 3, 4, 5, 6, 7];
const List<int> workdays = [1, 2, 3, 4, 5];

/// Короткое название дня недели (1 — пн) на языке приложения.
String weekdayShort(String locale, int weekday) =>
    // 2024-01-01 — понедельник.
    DateFormat.E(locale).format(DateTime(2024, 1, weekday));

/// «Каждый день», «По будням», «пн, ср, пт»; пусто — null.
String? scheduleLabel(AppLocalizations l10n, List<int> weekdays) {
  if (weekdays.isEmpty) return null;
  final days = ({...weekdays}.toList()..sort());
  if (days.length == 7) return l10n.scheduleEveryDay;
  if (days.length == 5 && days.every((d) => d <= 5)) {
    return l10n.scheduleWorkdays;
  }
  return days.map((d) => weekdayShort(l10n.localeName, d)).join(', ');
}

/// Диалог выбора дней; null — отмена, пустой список — убрать расписание.
Future<List<int>?> showScheduleDialog(BuildContext context, List<int> current) {
  final l10n = AppLocalizations.of(context)!;
  final chosen = {...current};
  return showDialog<List<int>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.scheduleTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  key: const Key('schedule_every_day'),
                  label: Text(l10n.scheduleEveryDay),
                  onPressed: () => setState(() {
                    chosen
                      ..clear()
                      ..addAll(everyDay);
                  }),
                ),
                ActionChip(
                  key: const Key('schedule_workdays'),
                  label: Text(l10n.scheduleWorkdays),
                  onPressed: () => setState(() {
                    chosen
                      ..clear()
                      ..addAll(workdays);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (var d = 1; d <= 7; d++)
                  FilterChip(
                    key: Key('schedule_day_$d'),
                    label: Text(weekdayShort(l10n.localeName, d)),
                    selected: chosen.contains(d),
                    onSelected: (on) =>
                        setState(() => on ? chosen.add(d) : chosen.remove(d)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.scheduleHint,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('schedule_save'),
            onPressed: () => Navigator.pop(context, chosen.toList()..sort()),
            child: Text(l10n.ok),
          ),
        ],
      ),
    ),
  );
}
