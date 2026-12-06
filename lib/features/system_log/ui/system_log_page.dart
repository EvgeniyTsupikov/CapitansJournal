// lib/features/system_log/ui/system_log_page.dart
//
// Системный журнал (Настройки → Для разработчиков): отчёты служебных
// операций, новые сверху.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/export/ui/restore_page.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/import/ui/import_plan_view.dart';
import 'package:flutter_test_logger/features/system_log/data/system_log_store.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class SystemLogPage extends StatefulWidget {
  const SystemLogPage({super.key, this.store});

  final SystemLogStore? store;

  @override
  State<SystemLogPage> createState() => _SystemLogPageState();
}

class _SystemLogPageState extends State<SystemLogPage> {
  late final SystemLogStore _store = widget.store ?? SystemLogStore();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _store.load().whenComplete(() {
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final events = _store.events;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.systemLog)),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : events.isEmpty
          ? Center(child: Text(l10n.systemLogEmpty))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: events.length,
              separatorBuilder: (_, __) => const Divider(height: 24),
              itemBuilder: (context, i) {
                final e = events[i];
                final title = switch (e.kind) {
                  SystemEventKind.textImport => l10n.importText,
                  SystemEventKind.zipImport => l10n.importZip,
                  SystemEventKind.backupRestore => l10n.restoreBackup,
                  _ => e.kind,
                };
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$title · ${formatDateTime(e.at)}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    if (e.kind == SystemEventKind.textImport ||
                        e.kind == SystemEventKind.zipImport)
                      ImportReportView(report: e.data)
                    else if (e.kind == SystemEventKind.backupRestore)
                      RestoreReportView(report: e.data)
                    else
                      Text('${e.data}'),
                  ],
                );
              },
            ),
    );
  }
}
