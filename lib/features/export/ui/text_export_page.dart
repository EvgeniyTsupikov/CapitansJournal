// lib/features/export/ui/text_export_page.dart
//
// Экспорт текстом: весь текст, который будет скопирован (можно выделить
// и прокрутить), и внизу — кнопка «Копировать». Формат — как у «Импорта
// текстом», поэтому скопированное можно вставить обратно.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/l10n/app_localizations.dart';

class TextExportPage extends StatelessWidget {
  const TextExportPage({super.key, required this.text, required this.summary});

  /// Что будет скопировано.
  final String text;

  /// Строка над текстом: период, дни и записи.
  final String summary;

  Future<void> _copy(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(SnackBar(content: Text(l10n.exportTextCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.exportText)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(summary, style: theme.textTheme.titleSmall),
          ),
          const Divider(height: 1),
          Expanded(
            child: Scrollbar(
              child: SingleChildScrollView(
                key: const Key('text_export_scroll'),
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  text,
                  key: const Key('text_export_text'),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
      // Кнопка — в нижней панели: всегда видна и не уходит под системные
      // кнопки (отступ снизу задаёт SystemBarsInset).
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          key: const Key('text_export_copy'),
          onPressed: () => _copy(context),
          icon: const Icon(Icons.copy),
          label: Text(l10n.exportTextCopy),
        ),
      ),
    );
  }
}
