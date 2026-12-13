// lib/features/developers/ui/debug_log_page.dart
//
// Журнал отладки (Настройки → «Для разработчиков»): новые строки сверху,
// копирование, отправка файлом и очистка.

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';
import 'package:flutter_test_logger/features/security/data/app_lock.dart';

class DebugLogPage extends StatefulWidget {
  const DebugLogPage({super.key});

  @override
  State<DebugLogPage> createState() => _DebugLogPageState();
}

class _DebugLogPageState extends State<DebugLogPage> {
  List<DebugLogEntry>? _entries;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final log = DebugLog.instance;
    await log.flush();
    final entries = await log.entries();
    if (!mounted) return;
    setState(() => _entries = entries.reversed.toList());
  }

  Future<void> _copy(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: await DebugLog.instance.asText()));
    messenger.showSnackBar(SnackBar(content: Text(l10n.debugLogCopied)));
  }

  Future<void> _share() async {
    final file = await DebugLog.instance.file();
    if (file != null && await file.exists()) {
      await AppLock.instance.whileAway(
        () => SharePlus.instance.share(
          ShareParams(files: [XFile(file.path, mimeType: 'text/plain')]),
        ),
      );
    } else {
      final text = await DebugLog.instance.asText();
      await AppLock.instance.whileAway(
        () => SharePlus.instance.share(ShareParams(text: text)),
      );
    }
  }

  Future<void> _clear(AppLocalizations l10n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.debugLogClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.clear),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await DebugLog.instance.clear();
    await _reload();
  }

  Color _levelColor(DebugLevel level, ColorScheme colors) => switch (level) {
        DebugLevel.error => colors.error,
        DebugLevel.warning => Colors.orange,
        DebugLevel.info => colors.onSurfaceVariant,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final entries = _entries;
    final hasEntries = entries != null && entries.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.debugLog),
        actions: [
          IconButton(
            tooltip: l10n.copy,
            icon: const Icon(Icons.copy),
            onPressed: hasEntries ? () => _copy(l10n) : null,
          ),
          IconButton(
            tooltip: l10n.debugLogShare,
            icon: const Icon(Icons.share),
            onPressed: hasEntries ? _share : null,
          ),
          IconButton(
            tooltip: l10n.debugLogClear,
            icon: const Icon(Icons.delete_outline),
            onPressed: hasEntries ? () => _clear(l10n) : null,
          ),
        ],
      ),
      body: entries == null
          ? const Center(child: CircularProgressIndicator())
          : entries.isEmpty
              ? Center(child: Text(l10n.debugLogEmpty))
              : RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const Divider(height: 12),
                    itemBuilder: (context, i) {
                      final e = entries[i];
                      final line = e.toLine();
                      final head = line.substring(0, line.indexOf(']') + 1);
                      return SelectableText.rich(
                        TextSpan(
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                          children: [
                            TextSpan(
                              text: head,
                              style: TextStyle(
                                color: _levelColor(e.level, colors),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(text: '\n${e.message}'),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
