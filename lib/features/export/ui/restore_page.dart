// lib/features/export/ui/restore_page.dart
//
// «Восстановить из копии»: что лежит в полной копии и сколько из этого
// нового — по категориям с галочками (что восстанавливать), галочка
// «Также настройки» и кнопка
// «Восстановить». Ничего не удаляется — добавляется только то, чего нет.
// После восстановления открытые экраны перечитывают данные
// ([dataRestored]), отчёт (только числа) — в системный журнал.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/core/storage/data_restored.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/export/data/backup_restore.dart';
import 'package:flutter_test_logger/features/export/data/data_category.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/system_log/data/system_log_store.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Название раздела копии.
String restoreSectionName(AppLocalizations l10n, RestoreSection section) =>
    switch (section) {
      RestoreSection.notes => l10n.restoreSectionNotes,
      RestoreSection.trash => l10n.restoreSectionTrash,
      RestoreSection.questFolders => l10n.restoreSectionQuestFolders,
      RestoreSection.quests => l10n.restoreSectionQuests,
      RestoreSection.templates => l10n.restoreSectionTemplates,
      RestoreSection.commands => l10n.restoreSectionCommands,
      RestoreSection.history => l10n.restoreSectionHistory,
      RestoreSection.facts => l10n.restoreSectionFacts,
      RestoreSection.supplementCategories =>
        l10n.restoreSectionSupplementCategories,
      RestoreSection.supplements => l10n.restoreSectionSupplements,
      RestoreSection.routineFolders => l10n.restoreSectionRoutineFolders,
      RestoreSection.routines => l10n.restoreSectionRoutines,
      RestoreSection.routineComplexes => l10n.restoreSectionRoutineComplexes,
      RestoreSection.exercises => l10n.restoreSectionExercises,
      RestoreSection.inventory => l10n.dataInventory,
      RestoreSection.supplementSlang => l10n.restoreSectionSlang,
      RestoreSection.flow => l10n.restoreSectionFlow,
      RestoreSection.settings => l10n.restoreSectionSettings,
    };

class RestorePage extends StatefulWidget {
  const RestorePage({
    super.key,
    required this.notes,
    required this.contents,
    required this.fileName,
    this.systemLog,
  });

  final NotesController notes;
  final BackupContents contents;
  final String fileName;
  final SystemLogStore? systemLog;

  @override
  State<RestorePage> createState() => _RestorePageState();
}

class _RestorePageState extends State<RestorePage> {
  RestorePlan? _plan;
  bool _busy = false;

  /// Настройки — по умолчанию, только если приложение пустое (новый
  /// телефон); иначе текущие настройки не трогаем.
  late bool _settings = widget.notes.notes.isEmpty;

  /// Какие категории восстанавливать (по умолчанию — все, где есть новое).
  Set<DataCategory>? _chosen;

  /// В копии / новых — по категориям (папки и квесты вместе и т.п.).
  (int, int) _counts(RestorePlan plan, DataCategory category) {
    var all = 0;
    var added = 0;
    for (final section in RestoreSection.values) {
      if (categoryOfSection(section) != category) continue;
      all += plan.inBackup[section] ?? 0;
      added += plan.toAdd[section] ?? 0;
    }
    return (all, added);
  }

  bool _anyChosen(RestorePlan plan) =>
      _settings || (_chosen ?? const {}).any((c) => _counts(plan, c).$2 > 0);

  @override
  void initState() {
    super.initState();
    _buildPlan();
  }

  Future<void> _buildPlan() async {
    final plan = await RestorePlan.build(
      widget.contents,
      currentNotes: widget.notes.notes,
    );
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _chosen ??= {
        for (final c in DataCategory.values)
          if (c != DataCategory.settings && _counts(plan, c).$2 > 0) c,
      };
    });
  }

  Future<void> _restore() async {
    final plan = _plan;
    if (plan == null || _busy) return;
    setState(() => _busy = true);
    final done = await plan.apply(
      notes: widget.notes,
      settings: _settings,
      only: {...?_chosen, if (_settings) DataCategory.settings},
    );
    dataRestored.value++;
    try {
      final log = widget.systemLog ?? SystemLogStore();
      if (widget.systemLog == null) await log.load();
      await log.add(SystemEventKind.backupRestore, {
        for (final e in done.entries) e.key.name: e.value,
      });
    } catch (error, stack) {
      DebugLog.instance.error(
        'Восстановление: не удалось записать отчёт',
        error,
        stack,
      );
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;
        return AlertDialog(
          title: Text(l10n.restoreDone),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RestoreReportView(
                  report: {for (final e in done.entries) e.key.name: e.value},
                ),
                if (_settings) ...[
                  const SizedBox(height: 12),
                  Text(l10n.restoreRestart),
                ],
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
    if (!mounted) return;
    // Пересчитать: после восстановления новых уже нет.
    setState(() => _plan = null);
    await _buildPlan();
  }

  /// Галочка категории: «в копии N · новых M»; нечего добавить —
  /// неактивна.
  Widget _categoryTile(
    AppLocalizations l10n,
    RestorePlan plan,
    DataCategory category,
  ) {
    final (all, added) = _counts(plan, category);
    final chosen = _chosen ?? const {};
    return CheckboxListTile(
      key: Key('restore_category_${category.name}'),
      dense: true,
      value: added > 0 && chosen.contains(category),
      onChanged: added == 0 || _busy
          ? null
          : (v) => setState(() {
              final next = {...chosen};
              if (v ?? false) {
                next.add(category);
              } else {
                next.remove(category);
              }
              _chosen = next;
            }),
      title: Text(dataCategoryName(l10n, category)),
      subtitle: Text(l10n.restoreCounts(all, added)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plan = _plan;
    final exportedAt = widget.contents.exportedAt;
    final grey = TextStyle(fontSize: 13, color: Colors.grey.shade600);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.restoreBackup)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.fileName, style: Theme.of(context).textTheme.titleMedium),
          if (exportedAt != null)
            Text(l10n.restoreFrom(formatDateTime(exportedAt))),
          const SizedBox(height: 8),
          Text(l10n.restoreBackupHint, style: grey),
          const SizedBox(height: 8),
          if (plan == null)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            Card(
              key: const Key('restore_plan'),
              child: Column(
                children: [
                  for (final category in DataCategory.values)
                    if (category != DataCategory.settings &&
                        _counts(plan, category).$1 > 0)
                      _categoryTile(l10n, plan, category),
                ],
              ),
            ),
            if ((plan.inBackup[RestoreSection.settings] ?? 0) > 0)
              CheckboxListTile(
                key: const Key('restore_settings'),
                contentPadding: EdgeInsets.zero,
                value: _settings,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _settings = value ?? false),
                title: Text(l10n.restoreSettings),
                subtitle: Text(l10n.restoreSettingsHint),
              ),
            if (_counts(plan, DataCategory.quests).$2 > 0 &&
                !(_chosen ?? const {}).contains(DataCategory.quests))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.restoreQuestsUnchecked,
                  key: const Key('restore_quests_warning'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 8),
            if (!_anyChosen(plan))
              Text(l10n.restoreNothing, key: const Key('restore_nothing'))
            else
              FilledButton.icon(
                key: const Key('restore_run'),
                onPressed: _busy ? null : _restore,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.restore),
                label: Text(l10n.restoreRun),
              ),
          ],
        ],
      ),
    );
  }
}

/// Отчёт о восстановлении: раздел → сколько добавлено. В диалоге и
/// в системном журнале.
class RestoreReportView extends StatelessWidget {
  const RestoreReportView({super.key, required this.report});

  final Map<String, Object?> report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      key: const Key('restore_report'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final section in RestoreSection.values)
          if (report[section.name] case final num count)
            Text('${restoreSectionName(l10n, section)}: +${count.toInt()}'),
      ],
    );
  }
}
