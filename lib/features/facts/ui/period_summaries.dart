// lib/features/facts/ui/period_summaries.dart
//
// Итоги периодов на экране: подпись периода («Неделя 49 · 01.12–07.12.2026»,
// «Декабрь 2026», «2026»), выбор периода (недели, месяцы или годы, где есть
// записи, и текущий; написанные отмечены) и окно правки итога.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/summary_period.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/notes/ui/note_dialogs.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

String _two(int v) => v.toString().padLeft(2, '0');

/// Подпись периода, который начинается в [start].
String summaryPeriodLabel(
  AppLocalizations l10n,
  SummaryPeriod period,
  DateTime start,
) {
  switch (period) {
    case SummaryPeriod.day:
      return formatDayKey(dayKey(start));
    case SummaryPeriod.week:
      final last = period.last(start);
      final range =
          '${_two(start.day)}.${_two(start.month)}–'
          '${_two(last.day)}.${_two(last.month)}.${last.year}';
      return l10n.summaryWeekLabel(isoWeekNumber(start), range);
    case SummaryPeriod.month:
      return '${l10n.monthName('${start.month}')} ${start.year}';
    case SummaryPeriod.year:
      return '${start.year}';
  }
}

/// «Итог недели», «Итог месяца»…
String summaryPeriodTitle(AppLocalizations l10n, SummaryPeriod period) =>
    switch (period) {
      SummaryPeriod.day => l10n.daySummary,
      SummaryPeriod.week => l10n.summaryWeek,
      SummaryPeriod.month => l10n.summaryMonth,
      SummaryPeriod.year => l10n.summaryYear,
    };

IconData summaryPeriodIcon(SummaryPeriod period) => switch (period) {
  SummaryPeriod.day => Icons.summarize_outlined,
  SummaryPeriod.week => Icons.view_week_outlined,
  SummaryPeriod.month => Icons.calendar_month_outlined,
  SummaryPeriod.year => Icons.event_note_outlined,
};

/// Сколько записей в периоде.
int notesInPeriod(Iterable<Note> notes, SummaryPeriod period, DateTime start) =>
    notes.where((n) => period.contains(start, n.createdAt)).length;

/// Выбор периода: текущий и все, где есть записи, новые сверху.
Future<DateTime?> pickSummaryPeriod(
  BuildContext context, {
  required SummaryPeriod period,
  required Iterable<Note> notes,
  required FactsStore facts,
  DateTime? now,
}) {
  final l10n = AppLocalizations.of(context)!;
  final counts = <DateTime, int>{period.start(now ?? DateTime.now()): 0};
  for (final note in notes) {
    final start = period.start(note.createdAt);
    counts[start] = (counts[start] ?? 0) + 1;
  }
  final starts = counts.keys.toList()..sort((a, b) => b.compareTo(a));
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      builder: (sheetContext, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${summaryPeriodTitle(l10n, period)} · '
              '${l10n.summaryChoosePeriod}',
              style: Theme.of(sheetContext).textTheme.titleMedium,
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scroll,
              itemCount: starts.length,
              itemBuilder: (_, i) {
                final start = starts[i];
                final written =
                    facts.summaryOf(period.kind, dayKey(start)) != null;
                return ListTile(
                  key: Key('summary_period_${dayKey(start)}'),
                  leading: Icon(summaryPeriodIcon(period)),
                  title: Text(summaryPeriodLabel(l10n, period, start)),
                  subtitle: Text(
                    written
                        ? '${l10n.noteCount(counts[start]!)} · '
                              '${l10n.summaryWritten}'
                        : l10n.noteCount(counts[start]!),
                  ),
                  trailing: written ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(sheetContext, start),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

/// Окно правки итога периода; true — итог изменён.
Future<bool> editPeriodSummary(
  BuildContext context, {
  required SummaryPeriod period,
  required DateTime start,
  required Iterable<Note> notes,
  required FactsStore facts,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final key = dayKey(start);
  final before = facts.summaryOf(period.kind, key) ?? '';
  final text = await showDayInfoDialog(
    context,
    title: summaryPeriodLabel(l10n, period, start),
    notesCount: notesInPeriod(notes, period, start),
    summary: before,
    fieldLabel: summaryPeriodTitle(l10n, period),
    fieldHint: period == SummaryPeriod.day
        ? l10n.daySummaryHint
        : l10n.summaryPeriodHint,
  );
  if (text == null || text.trim() == before) return false;
  await facts.setSummary(period.kind, key, text);
  return true;
}
