// lib/features/review/ui/week_review_page.dart
//
// «Недельный обзор» (меню «⋮» на главной): неделя со стрелками, цифры
// недели и их сравнение с прошлой неделей, серия активных дней и кнопка
// «Копировать текстом» (для заметки или экспорта).

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/facts/models/summary_period.dart';
import 'package:flutter_test_logger/features/facts/ui/period_summaries.dart';
import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/review/data/week_review.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class WeekReviewPage extends StatefulWidget {
  const WeekReviewPage({
    super.key,
    required this.notes,
    required this.quests,
    required this.flow,
    this.now,
  });

  final NotesController notes;
  final QuestsStore quests;
  final FlowStore flow;

  /// «Сейчас» — для тестов.
  final DateTime Function()? now;

  @override
  State<WeekReviewPage> createState() => _WeekReviewPageState();
}

class _WeekReviewPageState extends State<WeekReviewPage> {
  late DateTime _start = weekStartOf((widget.now ?? DateTime.now)());

  WeekReview _review() => WeekReview.compute(
    start: _start,
    today: (widget.now ?? DateTime.now)(),
    notes: widget.notes.notes,
    quests: widget.quests.quests,
    flow: [for (final d in widget.flow.days) ...widget.flow.itemsOn(d)],
    isDone: widget.flow.isDone,
  );

  void _shift(int weeks) => setState(
    () => _start = DateTime(_start.year, _start.month, _start.day + 7 * weeks),
  );

  /// Подпись изменения к прошлой неделе: «+3», «−1», «=».
  static String _delta(int now, int before) {
    final d = now - before;
    return d == 0 ? '=' : (d > 0 ? '+$d' : '−${-d}');
  }

  List<(String, String, String)> _rows(AppLocalizations l10n, WeekReview r) {
    final w = r.week;
    final p = r.previous;
    return [
      (l10n.weekReviewNotes, '${w.notes}', _delta(w.notes, p.notes)),
      (
        l10n.weekReviewQuestsDone,
        '${w.questsDone}',
        _delta(w.questsDone, p.questsDone),
      ),
      (
        l10n.weekReviewQuestsMissed,
        '${w.questsMissed}',
        _delta(w.questsMissed, p.questsMissed),
      ),
      (
        l10n.weekReviewPlan,
        w.flowTotal == 0
            ? '—'
            : '${w.flowDone}/${w.flowTotal} (${w.flowPercent}%)',
        _delta(w.flowDone, p.flowDone),
      ),
      (
        l10n.weekReviewActiveDays,
        '${w.activeDays}/7',
        _delta(w.activeDays, p.activeDays),
      ),
    ];
  }

  String _text(AppLocalizations l10n, WeekReview r) {
    final label = summaryPeriodLabel(l10n, SummaryPeriod.week, r.start);
    return [
      '${l10n.weekReviewTitle} · $label',
      for (final (name, value, delta) in _rows(l10n, r))
        '$name: $value ($delta)',
      '${l10n.weekReviewStreak}: ${r.streak}',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.weekReviewTitle)),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.notes,
          widget.quests,
          widget.flow,
        ]),
        builder: (context, _) {
          final r = _review();
          final label = summaryPeriodLabel(l10n, SummaryPeriod.week, r.start);
          final grey = TextStyle(color: Colors.grey.shade600);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  IconButton(
                    key: const Key('review_prev'),
                    tooltip: l10n.weekReviewPrev,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _shift(-1),
                  ),
                  Expanded(
                    child: Text(
                      label,
                      key: const Key('review_label'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    key: const Key('review_next'),
                    tooltip: l10n.weekReviewNext,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => _shift(1),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(l10n.weekReviewVsPrevious, style: grey),
              for (final (name, value, delta) in _rows(l10n, r))
                ListTile(
                  key: Key('review_row_$name'),
                  title: Text(name),
                  trailing: Text(
                    '$value  $delta',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ListTile(
                key: const Key('review_streak'),
                title: Text(l10n.weekReviewStreak),
                trailing: Text(
                  '${r.streak}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('review_copy'),
                icon: const Icon(Icons.copy),
                label: Text(l10n.weekReviewCopy),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await Clipboard.setData(ClipboardData(text: _text(l10n, r)));
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.weekReviewCopied)),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
