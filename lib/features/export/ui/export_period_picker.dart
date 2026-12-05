// lib/features/export/ui/export_period_picker.dart
//
// Выбор периода экспорта: все записи, день (календарь), месяц (год
// стрелками + 12 месяцев), год (годы, за которые есть записи) или
// промежуток дат (системный выбор диапазона).

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/export/data/export_period.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Подпись периода: «Все записи», «14 марта 2025 г.», «Март 2025», «2025»,
/// «1 мар. 2025 г. – 31 мар. 2025 г.».
String exportPeriodLabel(AppLocalizations l10n, ExportPeriod period) {
  final start = period.start;
  final last = period.lastDay;
  if (start == null || last == null) return l10n.exportPeriodAll;
  return switch (period.kind) {
    ExportPeriodKind.all => l10n.exportPeriodAll,
    ExportPeriodKind.day => DateFormat.yMMMMd(l10n.localeName).format(start),
    ExportPeriodKind.month =>
      '${l10n.monthName('${start.month}')} ${start.year}',
    ExportPeriodKind.year => '${start.year}',
    ExportPeriodKind.range =>
      '${DateFormat.yMMMd(l10n.localeName).format(start)} – '
          '${DateFormat.yMMMd(l10n.localeName).format(last)}',
  };
}

/// Диалог выбора периода; null — отменено.
/// [years] — годы, за которые есть записи (для выбора года и месяца).
Future<ExportPeriod?> pickExportPeriod(
  BuildContext context, {
  required ExportPeriod current,
  required List<int> years,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final kind = await showDialog<ExportPeriodKind>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: Text(l10n.exportPeriod),
      children: [
        for (final k in ExportPeriodKind.values)
          SimpleDialogOption(
            key: ValueKey('export_period_${k.name}'),
            onPressed: () => Navigator.pop(dialogContext, k),
            child: Row(
              children: [
                Icon(
                  k == current.kind
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(_kindName(l10n, k))),
              ],
            ),
          ),
      ],
    ),
  );
  if (kind == null || !context.mounted) return null;

  final now = DateTime.now();
  final initial = current.start ?? now;
  final first = DateTime(2000);
  final last = DateTime(now.year + 1, 12, 31);
  switch (kind) {
    case ExportPeriodKind.all:
      return const ExportPeriod.all();
    case ExportPeriodKind.day:
      final day = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: first,
        lastDate: last,
      );
      return day == null ? null : ExportPeriod.day(day);
    case ExportPeriodKind.month:
      return showDialog<ExportPeriod>(
        context: context,
        builder: (_) => _MonthPickerDialog(
          initialYear: initial.year,
          selected: current.kind == ExportPeriodKind.month ? current : null,
        ),
      );
    case ExportPeriodKind.year:
      final options = {...years, now.year}.toList()..sort((a, b) => b - a);
      final year = await showDialog<int>(
        context: context,
        builder: (dialogContext) => SimpleDialog(
          title: Text(l10n.exportPeriodYear),
          children: [
            for (final y in options)
              SimpleDialogOption(
                key: ValueKey('export_year_$y'),
                onPressed: () => Navigator.pop(dialogContext, y),
                child: Text('$y'),
              ),
          ],
        ),
      );
      return year == null ? null : ExportPeriod.year(year);
    case ExportPeriodKind.range:
      final range = await showDateRangePicker(
        context: context,
        firstDate: first,
        lastDate: last,
        initialDateRange: current.kind == ExportPeriodKind.range
            ? DateTimeRange(start: current.start!, end: current.lastDay!)
            : null,
      );
      return range == null ? null : ExportPeriod.range(range.start, range.end);
  }
}

String _kindName(AppLocalizations l10n, ExportPeriodKind kind) =>
    switch (kind) {
      ExportPeriodKind.all => l10n.exportPeriodAll,
      ExportPeriodKind.day => l10n.exportPeriodDay,
      ExportPeriodKind.month => l10n.exportPeriodMonth,
      ExportPeriodKind.year => l10n.exportPeriodYear,
      ExportPeriodKind.range => l10n.exportPeriodRange,
    };

/// Месяц: год стрелками, под ним 12 месяцев.
class _MonthPickerDialog extends StatefulWidget {
  const _MonthPickerDialog({required this.initialYear, this.selected});

  final int initialYear;
  final ExportPeriod? selected;

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  late int _year = widget.initialYear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = widget.selected?.start;
    return AlertDialog(
      title: Row(
        children: [
          IconButton(
            key: const Key('export_month_prev_year'),
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _year--),
          ),
          Expanded(child: Text('$_year', textAlign: TextAlign.center)),
          IconButton(
            key: const Key('export_month_next_year'),
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(() => _year++),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var m = 1; m <= 12; m++)
              SizedBox(
                width: 88,
                child: _monthButton(
                  l10n,
                  m,
                  selected != null &&
                      selected.year == _year &&
                      selected.month == m,
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
      ],
    );
  }

  Widget _monthButton(AppLocalizations l10n, int month, bool isSelected) {
    final child = Text(
      l10n.monthName('$month'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    void onPressed() =>
        Navigator.pop(context, ExportPeriod.month(_year, month));
    final key = ValueKey('export_month_$month');
    return isSelected
        ? FilledButton(key: key, onPressed: onPressed, child: child)
        : OutlinedButton(key: key, onPressed: onPressed, child: child);
  }
}
