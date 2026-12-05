// lib/features/calendar/ui/calendar_month_grid.dart
//
// Сетка месяца: строка дней недели (с понедельника) и клетки чисел.
// В клетке — число и точка, если в этот день есть записи; сегодняшний
// день обведён. Нажатие и долгое нажатие обрабатывает экран календаря.

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_notes.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class CalendarMonthGrid extends StatelessWidget {
  /// Показанный месяц (важны год и месяц).
  final DateTime month;

  /// Записи месяца по числам.
  final Map<int, List<Note>> notesByDay;

  /// Сегодняшняя дата — для выделения. В тестах подставляется своя.
  final DateTime today;

  /// Нажатие на число месяца.
  final void Function(int day) onDayTap;

  /// Долгое нажатие на число месяца, в котором есть записи.
  final void Function(int day) onDayLongPress;

  const CalendarMonthGrid({
    super.key,
    required this.month,
    required this.notesByDay,
    required this.today,
    required this.onDayTap,
    required this.onDayLongPress,
  });

  /// Сокращённые дни недели с понедельника на языке приложения.
  static List<String> weekdayNames(String localeName) {
    final format = DateFormat.E(localeName);
    // 7 декабря 2026 — понедельник.
    return [
      for (var i = 0; i < 7; i++) format.format(DateTime(2026, 12, 7 + i)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cells = monthGridCells(month);
    final names = weekdayNames(l10n.localeName);
    final weekendColor = Theme.of(context).colorScheme.error;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      names[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: i >= 5 ? weekendColor : null,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const Divider(height: 1),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final day in cells)
                day == null ? const SizedBox.shrink() : _dayCell(context, day),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dayCell(BuildContext context, int day) {
    final scheme = Theme.of(context).colorScheme;
    final count = notesByDay[day]?.length ?? 0;
    final isToday =
        today.year == month.year &&
        today.month == month.month &&
        today.day == day;

    return Padding(
      padding: const EdgeInsets.all(2),
      child: InkWell(
        key: ValueKey('grid_day_$day'),
        borderRadius: BorderRadius.circular(8),
        onTap: () => onDayTap(day),
        onLongPress: count > 0 ? () => onDayLongPress(day) : null,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: isToday
                ? Border.all(color: scheme.primary, width: 2)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                  color: isToday ? scheme.primary : null,
                ),
              ),
              const SizedBox(height: 4),
              // Метка записей: точка есть всегда одной высоты, чтобы числа
              // во всех клетках стояли на одной линии.
              Container(
                key: count > 0 ? ValueKey('grid_dot_$day') : null,
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: count > 0 ? scheme.primary : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
