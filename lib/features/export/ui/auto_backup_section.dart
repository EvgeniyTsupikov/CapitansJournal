// lib/features/export/ui/auto_backup_section.dart
//
// «Автокопия» на экране экспорта: переключатель, выбор папки, дата
// последней копии и кнопка «Сделать сейчас».

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/export/data/auto_backup.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/security/data/app_lock.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class AutoBackupSection extends StatefulWidget {
  const AutoBackupSection({super.key, this.pickDirectory});

  /// Выбор папки; null — отменено. По умолчанию — системный выбор.
  final Future<String?> Function()? pickDirectory;

  @override
  State<AutoBackupSection> createState() => _AutoBackupSectionState();
}

class _AutoBackupSectionState extends State<AutoBackupSection> {
  bool _enabled = false;
  bool _busy = false;
  String? _directory;
  DateTime? _last;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final enabled = await AutoBackup.isEnabled();
    final directory = await AutoBackup.chosenDirectory();
    final last = await AutoBackup.lastBackup();
    if (!mounted) return;
    setState(() {
      _enabled = enabled;
      _directory = directory;
      _last = last;
    });
  }

  Future<void> _pick() async {
    final path = await (widget.pickDirectory ?? _pickWithDialog)();
    if (path == null) return;
    await AutoBackup.setDirectory(path);
    await _reload();
  }

  static Future<String?> _pickWithDialog() =>
      // Путь нужен для записи через dart:io; если его не прочитать или в него
      // нельзя писать, автокопия уйдёт в папку приложения.
      // ignore: deprecated_member_use
      AppLock.instance.whileAway(() => FilePicker.getDirectoryPath());

  Future<void> _now() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final notes = await NotesRepository.instance.loadAll();
    final result = await AutoBackup().runIfDue(notes: notes, force: true);
    if (!mounted) return;
    setState(() => _busy = false);
    await _reload();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result.status) {
          AutoBackupStatus.saved => l10n.autoBackupSaved,
          AutoBackupStatus.savedInFallback => l10n.autoBackupSavedFallback,
          _ => l10n.autoBackupFailed,
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final last = _last;
    return Column(
      key: const Key('auto_backup_section'),
      children: [
        SwitchListTile(
          key: const Key('auto_backup_switch'),
          title: Text(l10n.autoBackup),
          subtitle: Text(l10n.autoBackupHint(AutoBackup.keep)),
          value: _enabled,
          onChanged: (value) async {
            await AutoBackup.setEnabled(value);
            await _reload();
          },
        ),
        ListTile(
          key: const Key('auto_backup_folder'),
          leading: const Icon(Icons.folder_outlined),
          title: Text(l10n.autoBackupFolder),
          subtitle: Text(_directory ?? l10n.autoBackupFolderDefault),
          onTap: _pick,
        ),
        ListTile(
          key: const Key('auto_backup_now'),
          leading: _busy
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.backup_outlined),
          title: Text(l10n.autoBackupNow),
          subtitle: Text(
            last == null
                ? l10n.autoBackupNever
                : l10n.autoBackupLast(formatDateTime(last)),
          ),
          onTap: _busy ? null : _now,
        ),
      ],
    );
  }
}
