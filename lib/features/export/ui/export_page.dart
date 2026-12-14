// lib/features/export/ui/export_page.dart
//
// Меню «Импорт и экспорт» (Настройки → Данные): экспорт в Markdown для
// Obsidian с полной резервной копией — сохранить ZIP на устройстве (в
// выбранную папку) или отправить через «Поделиться», — и импорт текстом
// из старой версии и из ZIP экспорта. Период экспорта — все записи (с
// полной копией) или день, месяц, год, промежуток дат (только файлы дней
// за период). «Экспорт текстом» показывает текст за период и копирует его.
// «Что экспортировать» — галочки категорий данных (записи, квесты,
// БАДы, настройки…) для экспорта всех записей; за период — только записи.
// «Восстановить из копии» — полная копия из ZIP экспорта.

import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
import 'package:flutter_test_logger/features/facts/models/summary_period.dart';
import 'package:flutter_test_logger/features/facts/ui/period_summaries.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/export/data/text_export.dart';
import 'package:flutter_test_logger/features/export/ui/text_export_page.dart';
import 'package:flutter_test_logger/features/import/data/zip_import.dart';
import 'package:flutter_test_logger/features/import/ui/text_import_page.dart';
import 'package:flutter_test_logger/features/import/ui/zip_import_page.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/export/data/backup_data.dart';
import 'package:flutter_test_logger/features/export/data/data_category.dart';
import 'package:flutter_test_logger/features/export/data/export_period.dart';
import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/export/ui/auto_backup_section.dart';
import 'package:flutter_test_logger/features/export/ui/export_period_picker.dart';
import 'package:flutter_test_logger/features/export/ui/restore_page.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';
import 'package:flutter_test_logger/features/security/data/app_lock.dart';

class ExportPage extends StatefulWidget {
  const ExportPage({super.key, this.notes, this.saveFile, this.pickZip});

  /// Выбор ZIP для импорта: имя и содержимое, null — отменено.
  /// По умолчанию — системный выбор файла (тесты подменяют).
  final Future<(String, Uint8List)?> Function()? pickZip;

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
  Set<DataCategory> _categories = DataCategory.values.toSet();
  final _zipPassword = TextEditingController();

  @override
  void dispose() {
    _zipPassword.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    loadExportLayout().then((value) {
      if (mounted) setState(() => _layout = value);
    });
    loadExportCategories().then((value) {
      if (mounted) setState(() => _categories = value);
    });
  }

  /// Галочки «Что экспортировать»; выбор запоминается.
  Future<void> _chooseCategories(AppLocalizations l10n) async {
    var chosen = {..._categories};
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.exportCategories),
          contentPadding: const EdgeInsets.only(top: 12),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CheckboxListTile(
                  key: const Key('export_category_all'),
                  value: chosen.length == DataCategory.values.length
                      ? true
                      : chosen.isEmpty
                      ? false
                      : null,
                  tristate: true,
                  title: Text(l10n.dataAll),
                  onChanged: (_) => setDialogState(() {
                    chosen = chosen.length == DataCategory.values.length
                        ? <DataCategory>{}
                        : DataCategory.values.toSet();
                  }),
                ),
                const Divider(height: 1),
                for (final c in DataCategory.values)
                  CheckboxListTile(
                    key: Key('export_category_${c.name}'),
                    dense: true,
                    value: chosen.contains(c),
                    title: Text(dataCategoryName(l10n, c)),
                    onChanged: (v) => setDialogState(() {
                      chosen = {...chosen};
                      if (v ?? false) {
                        chosen.add(c);
                      } else {
                        chosen.remove(c);
                      }
                    }),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('export_categories_save'),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _categories = chosen);
    await saveExportCategories(chosen);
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

  /// ZIP с файлами дней для Obsidian и копией выбранных данных (за
  /// период — только файлы дней); null — экспортировать нечего.
  Future<(String, Uint8List)?> _buildZip(AppLocalizations l10n) async {
    final allNotes = await NotesRepository.instance.loadAll();
    final period = _period;
    final withNotes = !period.isAll || _categories.contains(DataCategory.notes);
    final notes = withNotes ? period.filter(allNotes) : const <Note>[];
    final backup = period.isAll && _categories.isNotEmpty
        ? filterBackup(await collectBackup(allNotes), _categories)
        : null;
    if (notes.isEmpty && (backup == null || backup.isEmpty)) return null;
    final facts = FactsStore();
    await facts.load();
    final now = DateTime.now();
    final bytes = MarkdownExport.buildZip(
      notes: notes,
      backup: backup,
      exportedAt: now,
      notesHeading: l10n.exportNotesHeading,
      summaryHeading: l10n.daySummary,
      layout: _layout,
      password: _zipPassword.text,
      summaries: facts.summaries(FactKind.summary),
      summaryFiles: _summaryFiles(l10n, facts, notes),
      locations: {
        for (final fact in facts.facts)
          if (facts.acceptedLocation(fact.day) case final accepted?)
            fact.day: FactLocation.fromJson(accepted.value).text,
      },
    );
    final name = MarkdownExport.zipFileName(
      now,
      periodSuffix: period.fileSuffix,
    );
    return (name, Uint8List.fromList(bytes));
  }

  /// Файлы итогов недель, месяцев и лет — за периоды, где есть
  /// экспортируемые записи (при «Все записи» с записями — все итоги).
  Map<String, String> _summaryFiles(
    AppLocalizations l10n,
    FactsStore facts,
    List<Note> notes,
  ) {
    final files = <String, String>{};
    for (final period in [
      SummaryPeriod.week,
      SummaryPeriod.month,
      SummaryPeriod.year,
    ]) {
      facts.summaries(period.kind).forEach((day, text) {
        final start = DateTime.parse(day);
        final inExport = _period.isAll
            ? notes.isNotEmpty
            : notes.any((n) => period.contains(start, n.createdAt));
        if (!inExport) return;
        final name = switch (period) {
          SummaryPeriod.week =>
            // Год недели ISO — год её четверга.
            '${DateTime(start.year, start.month, start.day + 3).year}-W'
                '${isoWeekNumber(start).toString().padLeft(2, '0')}',
          SummaryPeriod.month => day.substring(0, 7),
          _ => day.substring(0, 4),
        };
        files['${MarkdownExport.summariesFolder}/$name.md'] =
            MarkdownExport.buildSummaryFile(
              period: period.name,
              start: day,
              end: dayKey(period.last(start)),
              title:
                  '${summaryPeriodTitle(l10n, period)} · '
                  '${summaryPeriodLabel(l10n, period, start)}',
              text: text,
            );
      });
    }
    return files;
  }

  static Future<(String, Uint8List)?> _pickZipWithDialog() async {
    final file = await AppLock.instance.whileAway(
      () => FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['zip'],
      ),
    );
    if (file == null) return null;
    return (file.name, await file.readAsBytes());
  }

  /// Экспорт текстом: записи за период — на экран с кнопкой «Копировать».
  Future<void> _exportText(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final period = _period;
    final notes = period.filter(await NotesRepository.instance.loadAll());
    if (!mounted) return;
    if (notes.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            period.isAll ? l10n.exportNoNotes : l10n.exportNoNotesInPeriod,
          ),
        ),
      );
      return;
    }
    final days = {for (final n in notes) MarkdownExport.dayKey(n.createdAt)};
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => TextExportPage(
          text: buildExportText(notes),
          summary:
              '${exportPeriodLabel(l10n, period)} · '
              '${l10n.importTextSummary(days.length, notes.length)}',
        ),
      ),
    );
  }

  /// Восстановление из полной копии: выбрать ZIP экспорта, найти в нём
  /// копию и показать, что из неё добавится.
  Future<void> _restore(AppLocalizations l10n, NotesController notes) async {
    final picked = await _pickAndParseZip(l10n);
    if (picked == null || !mounted) return;
    final (name, result) = picked;
    final backup = result.backup;
    if (backup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.backupDamaged ? l10n.restoreBadBackup : l10n.restoreNoBackup,
          ),
        ),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            RestorePage(notes: notes, contents: backup, fileName: name),
      ),
    );
  }

  /// Выбор и разбор ZIP; ошибки — сообщением, null — отменено или ошибка.
  Future<(String, ZipImportResult)?> _pickAndParseZip(
    AppLocalizations l10n,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final (String, Uint8List)? picked;
    try {
      picked = await (widget.pickZip ?? _pickZipWithDialog)();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.importZipBad}: $e')),
      );
      return null;
    }
    if (picked == null) return null;
    String? password;
    var wrong = false;
    while (true) {
      try {
        return (picked.$1, parseZipImport(picked.$2, password: password));
      } on ZipPasswordException catch (e) {
        wrong = e.wrong;
        if (!mounted) return null;
        password = await _askZipPassword(l10n, wrong: wrong);
        if (password == null) return null;
      } on FormatException {
        messenger.showSnackBar(SnackBar(content: Text(l10n.importZipBad)));
        return null;
      }
    }
  }

  Future<String?> _askZipPassword(
    AppLocalizations l10n, {
    required bool wrong,
  }) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          key: const Key('zip_password_input'),
          controller: controller,
          obscureText: true,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.zipPasswordField,
            helperText: wrong ? l10n.zipPasswordWrong : l10n.zipPasswordPrompt,
          ),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  /// Импорт из ZIP: выбрать архив, разобрать и показать, что найдено.
  Future<void> _importZip(AppLocalizations l10n, NotesController notes) async {
    final navigator = Navigator.of(context);
    final picked = await _pickAndParseZip(l10n);
    if (picked == null || !mounted) return;
    final (name, result) = picked;
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ZipImportPage(notes: notes, fileName: name, result: result),
      ),
    );
  }

  static Future<bool> _saveWithDialog(String name, Uint8List bytes) async {
    final uri = await AppLock.instance.whileAway(
      () => FilePicker.saveFile(
        fileName: name,
        bytes: bytes,
        mimeType: 'application/zip',
      ),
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
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              !_period.isAll
                  ? l10n.exportNoNotesInPeriod
                  : _categories.isEmpty
                  ? l10n.exportNothingChosen
                  : l10n.exportNoNotes,
            ),
          ),
        );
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
      await AppLock.instance.whileAway(
        () => SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path, mimeType: 'application/zip')],
            subject: name,
          ),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              key: const Key('export_zip_password'),
              controller: _zipPassword,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.zipPassword,
                helperText: l10n.zipPasswordHint,
                prefixIcon: const Icon(Icons.lock_outline),
              ),
            ),
          ),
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
            key: const Key('export_categories'),
            leading: const Icon(Icons.checklist),
            title: Text(l10n.exportCategories),
            subtitle: Text(
              _period.isAll
                  ? dataCategoriesLabel(l10n, _categories)
                  : l10n.exportCategoriesPeriodHint,
            ),
            enabled: _period.isAll && !_exporting,
            onTap: () => _chooseCategories(l10n),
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
          ListTile(
            key: const Key('export_text'),
            leading: const Icon(Icons.notes),
            title: Text(l10n.exportText),
            subtitle: Text(l10n.exportTextSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: _exporting ? null : () => _exportText(l10n),
          ),
          _SectionHeader(l10n.autoBackup),
          const AutoBackupSection(),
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
            ListTile(
              key: const Key('zip_import_tile'),
              leading: const Icon(Icons.folder_zip_outlined),
              title: Text(l10n.importZip),
              subtitle: Text(l10n.importZipSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _importZip(l10n, notes),
            ),
            ListTile(
              key: const Key('restore_backup_tile'),
              leading: const Icon(Icons.settings_backup_restore),
              title: Text(l10n.restoreBackup),
              subtitle: Text(l10n.restoreBackupSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _restore(l10n, notes),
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
