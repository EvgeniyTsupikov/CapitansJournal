// lib/features/import/ui/text_import_page.dart
//
// «Импорт текстом»: вставить текст за месяц из старой версии приложения,
// разобрать его на дни и записи, посмотреть, что получилось, и добавить
// новые записи ([ImportPlanView]). Повторы (та же дата, время и текст)
// пропускаются. Весь разбор — на телефоне, текст никуда не отправляется.

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:flutter_test_logger/features/import/data/import_plan.dart';
import 'package:flutter_test_logger/features/import/data/text_import.dart';
import 'package:flutter_test_logger/features/import/ui/import_plan_view.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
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
      body: ListView(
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
          if (plan != null)
            ImportPlanView(
              plan: plan,
              notes: widget.notes,
              source: ImportSource.paste,
              systemLog: widget.systemLog,
            ),
        ],
      ),
    );
  }
}
