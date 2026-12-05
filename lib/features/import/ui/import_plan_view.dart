// lib/features/import/ui/import_plan_view.dart
//
// Общая часть импорта (текстом и из ZIP): что найдено — дни, записи,
// новые и повторы, неразобранные строки, — кнопка «Импортировать» и отчёт
// после импорта. Отчёт сохраняется в системный журнал (без текста записей).

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/features/import/data/import_plan.dart';
import 'package:flutter_test_logger/features/import/data/text_import.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/system_log/data/system_log_store.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class ImportPlanView extends StatefulWidget {
  const ImportPlanView({
    super.key,
    required this.plan,
    required this.notes,
    required this.source,
    this.systemLog,
  });

  final ImportPlan plan;
  final NotesController notes;
  final ImportSource source;

  /// Куда писать отчёт; по умолчанию — общий системный журнал.
  final SystemLogStore? systemLog;

  @override
  State<ImportPlanView> createState() => _ImportPlanViewState();
}

class _ImportPlanViewState extends State<ImportPlanView> {
  late ImportPlan _plan = widget.plan;
  bool _busy = false;

  @override
  void didUpdateWidget(ImportPlanView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plan != widget.plan) _plan = widget.plan;
  }

  String get _logKind => widget.source == ImportSource.zip
      ? SystemEventKind.zipImport
      : SystemEventKind.textImport;

  Future<void> _import() async {
    final plan = _plan;
    if (plan.toAdd.isEmpty || _busy) return;
    setState(() => _busy = true);
    final added = await widget.notes.importNotes([
      for (final n in plan.toAdd) Note(text: n.text, createdAt: n.at),
    ]);
    final report = ImportReport.from(plan, source: widget.source, added: added);
    try {
      final log = widget.systemLog ?? SystemLogStore();
      if (widget.systemLog == null) await log.load();
      await log.add(_logKind, report.toJson());
    } catch (error, stack) {
      DebugLog.instance.error(
        'Импорт: не удалось записать отчёт',
        error,
        stack,
      );
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      // После импорта всё добавленное — уже «повторы».
      _plan = planImport(plan.parsed, widget.notes.notes);
    });
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;
        return AlertDialog(
          title: Text(l10n.importTextDone),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ImportReportView(report: report.toJson()),
                const SizedBox(height: 12),
                Text(
                  l10n.importTextLogged,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.close),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _preview(l10n, _plan),
    );
  }

  List<Widget> _preview(AppLocalizations l10n, ImportPlan plan) {
    final parsed = plan.parsed;
    if (parsed.notes.isEmpty) {
      return [
        const SizedBox(height: 16),
        Text(l10n.importTextNoNotes, key: const Key('import_no_notes')),
        ..._warnings(l10n, parsed.warnings),
      ];
    }
    final days = parsed.days;
    final dayFormat = DateFormat.yMMMEd(l10n.localeName);
    final perDay = <DateTime, int>{};
    for (final n in parsed.notes) {
      final d = DateTime(n.at.year, n.at.month, n.at.day);
      perDay[d] = (perDay[d] ?? 0) + 1;
    }
    final sorted = [...days]..sort();
    final short = DateFormat.yMd(l10n.localeName);
    return [
      const SizedBox(height: 16),
      Card(
        key: const Key('import_preview'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.importTextSummary(days.length, parsed.notes.length),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                l10n.importTextPeriod(
                  short.format(sorted.first),
                  short.format(sorted.last),
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.importTextNew(plan.toAdd.length)),
              Text(l10n.importTextDuplicates(plan.duplicates)),
              if (parsed.warnings.isNotEmpty)
                Text(l10n.importTextWarnings(parsed.warnings.length)),
            ],
          ),
        ),
      ),
      ..._warnings(l10n, parsed.warnings),
      ExpansionTile(
        title: Text(l10n.importTextSummary(days.length, parsed.notes.length)),
        tilePadding: EdgeInsets.zero,
        children: [
          for (final d in days)
            ListTile(
              dense: true,
              title: Text(dayFormat.format(d)),
              trailing: Text('${perDay[d]}'),
            ),
        ],
      ),
      const SizedBox(height: 8),
      if (plan.toAdd.isEmpty)
        Text(l10n.importTextNothingNew, key: const Key('import_nothing_new'))
      else
        FilledButton.icon(
          key: const Key('import_run'),
          onPressed: _busy ? null : _import,
          icon: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.download),
          label: Text(l10n.importTextRun(plan.toAdd.length)),
        ),
    ];
  }

  List<Widget> _warnings(AppLocalizations l10n, List<ImportWarning> warnings) {
    if (warnings.isEmpty) return const [];
    final style = TextStyle(fontSize: 13, color: Colors.orange.shade800);
    return [
      const SizedBox(height: 8),
      for (final w in warnings.take(20))
        Text(
          importIssueText(l10n, w.issue.name, w.line, file: w.file),
          style: style,
        ),
      if (warnings.length > 20) Text('…', style: style),
    ];
  }
}

/// Описание предупреждения по имени [ImportIssue]; [file] — файл в архиве.
String importIssueText(
  AppLocalizations l10n,
  String issue,
  int line, {
  String? file,
}) {
  final text = switch (issue) {
    'badDate' => l10n.importTextIssueBadDate(line),
    'badTime' => l10n.importTextIssueBadTime(line),
    'emptyNote' => l10n.importTextIssueEmptyNote(line),
    'noDate' => l10n.importTextIssueNoDate(line),
    'unrecognized' => l10n.importTextIssueUnrecognized(line),
    _ => l10n.importTextIssueBeforeFirstDate(line),
  };
  return file == null ? text : '$file · $text';
}

/// Отчёт об импорте ([ImportReport.toJson]) — в диалоге и в системном
/// журнале.
class ImportReportView extends StatelessWidget {
  const ImportReportView({super.key, required this.report});

  final Map<String, Object?> report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    int n(String key) => (report[key] as num?)?.toInt() ?? 0;
    String day(Object? key) {
      if (key is! String) return '—';
      final d = DateTime.tryParse(key);
      return d == null ? key : DateFormat.yMd(l10n.localeName).format(d);
    }

    final lines = [
      for (final w in (report['warning_lines'] as List? ?? const []))
        if (w is Map)
          importIssueText(
            l10n,
            '${w['issue']}',
            (w['line'] as num?)?.toInt() ?? 0,
            file: w['file'] as String?,
          ),
    ];
    return Column(
      key: const Key('import_report'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.importTextSummary(n('days'), n('found'))),
        if (report['first_day'] != null)
          Text(
            l10n.importTextPeriod(
              day(report['first_day']),
              day(report['last_day']),
            ),
          ),
        Text(l10n.importTextAdded(n('added'))),
        Text(l10n.importTextDuplicates(n('duplicates'))),
        if (n('failed') > 0) Text(l10n.importTextFailed(n('failed'))),
        if (n('warnings') > 0) Text(l10n.importTextWarnings(n('warnings'))),
        for (final line in lines.take(10))
          Text(
            line,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        if (lines.length > 10) const Text('…'),
      ],
    );
  }
}
