// lib/features/export/ui/export_page.dart
//
// Меню «Импорт и экспорт» (Настройки → Данные): экспорт в Markdown для
// Obsidian с полной резервной копией — сохранить ZIP на устройстве (в
// выбранную папку) или отправить через «Поделиться», — и импорт текстом
// из старой версии. Период экспорта — все записи (с полной копией) или
// день, месяц, год, промежуток дат (только файлы дней за период).
// Позже — восстановление из копии и импорт из файла.

import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
import 'package:flutter_test_logger/features/import/ui/text_import_page.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/export/data/backup_data.dart';
import 'package:flutter_test_logger/features/export/data/export_period.dart';
import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/export/ui/export_period_picker.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class ExportPage extends StatefulWidget {
  const ExportPage({super.key, this.notes, this.saveFile});

  /// Сохранение файла в выбранное место; true — сохранён, false — отменено.
  /// По умолчанию — системный диалог «Сохранить как» (тесты подменяют).
  final Future<bool> Function(String name, Uint8List bytes)? saveFile;

  /// Записи — для «Импорта текстом». Без них пункт не показывается.
  final NotesController? notes;

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  bool _exporting = false;
  ExportLayout _layout = ExportLayout.flat;
  ExportPeriod _period = const ExportPeriod.all();

  @override
  void initState() {
    super.initState();
    loadExportLayout().then((value) {
      if (mounted) setState(() => _layout = value);
    });
  }

  String _layoutName(AppLocalizations l10n, ExportLayout layout) =>
      switch (layout) {
        ExportLayout.flat => l10n.exportLayoutFlat,
        ExportLayout.byYearMonth => l10n.exportLayoutByYearMonth,
      };

  Future<void> _chooseLayout(AppLocalizations l10n) async {
    final chosen = await showDialog<ExportLayout>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.exportLayout),
        children: [
          for (final layout in ExportLayout.values)
            SimpleDialogOption(
              key: ValueKey('export_layout_${layout.name}'),
              onPressed: () => Navigator.pop(dialogContext, layout),
              child: Row(
                children: [
                  Icon(
                    layout == _layout
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_layoutName(l10n, layout))),
                ],
              ),
            ),
        ],
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() => _layout = chosen);
    await saveExportLayout(chosen);
  }

  Future<void> _choosePeriod() async {
    final notes = await NotesRepository.instance.loadAll();
    if (!mounted) return;
    final chosen = await pickExportPeriod(
      context,
      current: _period,
      years: {for (final n in notes) n.createdAt.year}.toList(),
    );
    if (chosen == null || !mounted) return;
    setState(() => _period = chosen);
  }

  /// ZIP с файлами дней для Obsidian и копией всех данных (за период —
  /// только файлы дней); null — записей нет.
  Future<(String, Uint8List)?> _buildZip(AppLocalizations l10n) async {
    final allNotes = await NotesRepository.instance.loadAll();
    final period = _period;
    final notes = period.filter(allNotes);
    if (notes.isEmpty) return null;
    final backup = period.isAll ? await collectBackup(allNotes) : null;
    final facts = FactsStore();
    await facts.load();
    final now = DateTime.now();
    final bytes = MarkdownExport.buildZip(
      notes: notes,
      backup: backup,
      exportedAt: now,
      notesHeading: l10n.exportNotesHeading,
      layout: _layout,
      locations: {
        for (final fact in facts.facts)
          if (facts.acceptedLocation(fact.day) case final accepted?)
            fact.day: FactLocation.fromJson(accepted.value).text,
      },
    );
    final name =
        MarkdownExport.zipFileName(now, periodSuffix: period.fileSuffix);
    return (name, Uint8List.fromList(bytes));
  }

  static Future<bool> _saveWithDialog(String name, Uint8List bytes) async {
    final uri = await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: 'application/zip',
    );
    return uri != null;
  }

  /// Собирает ZIP и передаёт его [deliver]; ошибки и «нет записей» —
  /// сообщением внизу экрана.
  Future<void> _export(
    AppLocalizations l10n,
    Future<void> Function(String name, Uint8List bytes) deliver,
  ) async {
    if (_exporting) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    try {
      final zip = await _buildZip(l10n);
      if (zip == null) {
        messenger.showSnackBar(SnackBar(
          content: Text(
            _period.isAll ? l10n.exportNoNotes : l10n.exportNoNotesInPeriod,
          ),
        ));
        return;
      }
      await deliver(zip.$1, zip.$2);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.exportFailed}: $e')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  /// Сохранить на устройстве: системный диалог «Сохранить как» — можно
  /// выбрать «Загрузки», «Документы» или папку хранилища Obsidian.
  Future<void> _saveToDevice(AppLocalizations l10n) {
    final messenger = ScaffoldMessenger.of(context);
    return _export(l10n, (name, bytes) async {
      final saved = await (widget.saveFile ?? _saveWithDialog)(name, bytes);
      if (saved) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportSaved(name))));
      }
    });
  }

  /// Отправить: системное меню «Поделиться» (мессенджер, почта, ПК).
  Future<void> _share(AppLocalizations l10n) {
    return _export(l10n, (name, bytes) async {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/zip')],
          subject: name,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.exportMenu)),
      body: ListView(
        children: [
          _SectionHeader(l10n.importExportSectionExport),
          ListTile(
            key: const Key('export_layout'),
            leading: const Icon(Icons.account_tree_outlined),
            title: Text(l10n.exportLayout),
            subtitle: Text(
              _layout == ExportLayout.byYearMonth
                  ? '${_layoutName(l10n, _layout)}\n'
                        '${l10n.exportLayoutByYearMonthHint}'
                  : _layoutName(l10n, _layout),
            ),
            onTap: () => _chooseLayout(l10n),
          ),
          ListTile(
            key: const Key('export_period'),
            leading: const Icon(Icons.date_range),
            title: Text(l10n.exportPeriod),
            subtitle: Text(
              _period.isAll
                  ? exportPeriodLabel(l10n, _period)
                  : '${exportPeriodLabel(l10n, _period)}\n'
                        '${l10n.exportPeriodPartialHint}',
            ),
            onTap: _exporting ? null : _choosePeriod,
          ),
          ListTile(
            key: const Key('export_save'),
            leading: _exporting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_alt),
            title: Text(l10n.exportSaveToDevice),
            subtitle: Text(l10n.exportSaveToDeviceSubtitle),
            onTap: _exporting ? null : () => _saveToDevice(l10n),
          ),
          ListTile(
            key: const Key('export_share'),
            leading: const Icon(Icons.ios_share),
            title: Text(l10n.exportMarkdown),
            subtitle: Text(l10n.exportMarkdownSubtitle),
            onTap: _exporting ? null : () => _share(l10n),
          ),
          if (widget.notes case final notes?) ...[
            _SectionHeader(l10n.importExportSectionImport),
            ListTile(
              key: const Key('text_import_tile'),
              leading: const Icon(Icons.post_add),
              title: Text(l10n.importText),
              subtitle: Text(l10n.importTextSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TextImportPage(notes: notes),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Серый заголовок раздела.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey,
        ),
      ),
    );
  }
}
