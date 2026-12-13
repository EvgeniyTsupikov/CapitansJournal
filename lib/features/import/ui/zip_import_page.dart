// lib/features/import/ui/zip_import_page.dart
//
// Импорт из ZIP: архив уже разобран ([parseZipImport]); здесь — имя файла,
// сколько файлов с записями прочитано и сколько пропущено, затем тот же
// предпросмотр и кнопка «Импортировать», что у «Импорта текстом».
// Повторы (та же дата, время и текст) пропускаются. Если в архиве есть
// полная копия — кнопка «Восстановить из полной копии».

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/export/ui/restore_page.dart';
import 'package:flutter_test_logger/features/import/data/import_plan.dart';
import 'package:flutter_test_logger/features/import/data/zip_import.dart';
import 'package:flutter_test_logger/features/import/ui/import_plan_view.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/system_log/data/system_log_store.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class ZipImportPage extends StatefulWidget {
  const ZipImportPage({
    super.key,
    required this.notes,
    required this.fileName,
    required this.result,
    this.systemLog,
  });

  final NotesController notes;
  final String fileName;
  final ZipImportResult result;
  final SystemLogStore? systemLog;

  @override
  State<ZipImportPage> createState() => _ZipImportPageState();
}

class _ZipImportPageState extends State<ZipImportPage> {
  late final ImportPlan _plan = planImport(
    widget.result.parsed,
    widget.notes.notes,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final grey = TextStyle(fontSize: 12, color: Colors.grey.shade600);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.importZip)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.fileName, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            l10n.importZipFiles(
              widget.result.filesRead,
              widget.result.filesSkipped,
            ),
            key: const Key('zip_import_files'),
          ),
          if (widget.result.backup case final backup?) ...[
            const SizedBox(height: 12),
            Card(
              key: const Key('zip_import_backup'),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.restoreArchiveHasBackup),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const Key('zip_import_restore'),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => RestorePage(
                            notes: widget.notes,
                            contents: backup,
                            fileName: widget.fileName,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.restore),
                      label: Text(l10n.restoreFromArchive),
                    ),
                  ],
                ),
              ),
            ),
          ] else if (widget.result.backupDamaged) ...[
            const SizedBox(height: 4),
            Text(l10n.restoreBadBackup, style: grey),
          ],
          if (widget.result.parsed.notes.isEmpty) ...[
            const SizedBox(height: 16),
            Text(l10n.importTextNoNotes, key: const Key('import_no_notes')),
          ] else
            ImportPlanView(
              plan: _plan,
              notes: widget.notes,
              source: ImportSource.zip,
              systemLog: widget.systemLog,
            ),
        ],
      ),
    );
  }
}
