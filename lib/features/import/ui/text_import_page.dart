// lib/features/import/ui/text_import_page.dart
//
// «Импорт текстом»: вставить текст за месяц из старой версии приложения,
// разобрать его на дни и записи, посмотреть, что получилось, и добавить
// новые записи. Повторы (та же дата, время и текст) пропускаются.
// В конце — отчёт; он же сохраняется в системный журнал (без текста
// записей). Весь разбор — на телефоне, текст никуда не отправляется.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/features/import/data/import_plan.dart';
import 'package:flutter_test_logger/features/import/data/text_import.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/system_log/data/system_log_store.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Пример формата на экране.
const String textImportExample =
    '01.12.2025\n'
    '09:41: Проснулся\n'
    '11:33: Самолёт в 15:00\n'
    'вторая строка той же записи\n'
    '02.12.2025\n'
    '08:10: Утро';

class TextImportPage extends StatefulWidget {
  const TextImportPage({super.key, required this.notes, this.systemLog});

  final NotesController notes;

  /// Куда писать отчёт; по умолчанию — общий системный журнал.
  final SystemLogStore? systemLog;

  @override
  State<TextImportPage> createState() => _TextImportPageState();
}

class _TextImportPageState extends State<TextImportPage> {
  final TextEditingController _text = TextEditingController();
  ImportPlan? _plan;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.isEmpty) return;
    _text.text = text;
    _check();
  }

  void _clear() {
    _text.clear();
    setState(() => _plan = null);
  }

  void _check() {
    FocusScope.of(context).unfocus();
    setState(() {
      _plan = planImport(parseTextImport(_text.text), widget.notes.notes);
    });
  }

  Future<void> _import() async {
    final plan = _plan;
    if (plan == null || plan.toAdd.isEmpty || _busy) return;
    setState(() => _busy = true);
    final added = await widget.notes.importNotes([
      for (final n in plan.toAdd) Note(text: n.text, createdAt: n.at),
    ]);
    final report = ImportReport.from(
      plan,
      source: ImportSource.paste,
      added: added,
    );
    try {
      final log = widget.systemLog ?? SystemLogStore();
      if (widget.systemLog == null) await log.load();
      await log.add(SystemEventKind.textImport, report.toJson());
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
    final mono = TextStyle(
      fontFamily: 'monospace',
      fontSize: 13,
      color: Colors.grey.shade700,
    );
    final plan = _plan;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.importText)),
      // SafeArea: кнопка «Импортировать» внизу не уходит под системную
      // панель навигации.
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.importTextHint),
            const SizedBox(height: 8),
            ExpansionTile(
              key: const Key('import_example'),
              title: Text(l10n.importTextExample),
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              expandedAlignment: Alignment.centerLeft,
              children: [Text(textImportExample, style: mono)],
            ),
            TextField(
              key: const Key('import_text_field'),
              controller: _text,
              minLines: 6,
              maxLines: 14,
              onChanged: (_) {
                if (_plan != null) setState(() => _plan = null);
              },
              decoration: InputDecoration(
                hintText: l10n.importTextFieldHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: _clear,
                  icon: const Icon(Icons.clear),
                  label: Text(l10n.importTextClear),
                ),
                TextButton.icon(
                  onPressed: _paste,
                  icon: const Icon(Icons.content_paste),
                  label: Text(l10n.importTextPaste),
                ),
                FilledButton.tonal(
                  key: const Key('import_check'),
                  onPressed: _check,
                  child: Text(l10n.importTextCheck),
                ),
              ],
            ),
            if (plan != null) ..._preview(l10n, plan),
          ],
        ),
      ),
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
        Text(importIssueText(l10n, w.issue.name, w.line), style: style),
      if (warnings.length > 20) Text('…', style: style),
    ];
  }
}

/// Описание предупреждения по имени [ImportIssue].
String importIssueText(AppLocalizations l10n, String issue, int line) =>
    switch (issue) {
      'badDate' => l10n.importTextIssueBadDate(line),
      'badTime' => l10n.importTextIssueBadTime(line),
      'emptyNote' => l10n.importTextIssueEmptyNote(line),
      'noDate' => l10n.importTextIssueNoDate(line),
      _ => l10n.importTextIssueBeforeFirstDate(line),
    };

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
