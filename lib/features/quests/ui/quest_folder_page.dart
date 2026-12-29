// lib/features/quests/ui/quest_folder_page.dart
//
// Содержимое папки квестов: сначала вложенные папки (перетаскиваются),
// потом квесты. Кнопка «+» — «Новый квест» или «Новая папка», кнопка
// внизу слева — «Настройки квестов» (что и в каком порядке показывать).
// [folder] == null — первый экран вкладки «Квесты» (без своей шапки).
// Данные — QuestsStore, изменения сохраняются сразу.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/quests/data/quest_settings.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_search_page.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_settings_page.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_edit_page.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_dates.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_folder_picker.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_checklist_view.dart';

class QuestFolderPage extends StatelessWidget {
  final QuestsStore store;

  /// Открытая папка; null — первый экран.
  final QuestFolder? folder;

  /// Настройки квестов; по умолчанию — значения по умолчанию.
  final QuestSettings? settings;

  const QuestFolderPage({
    super.key,
    required this.store,
    this.folder,
    this.settings,
  });

  static final QuestSettings _defaults = QuestSettings();

  QuestSettings get _settings => settings ?? _defaults;

  String get _folderId => folder?.id ?? Quest.rootFolderId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([store, _settings]),
      builder: (context, _) {
        final l10n = AppLocalizations.of(context)!;
        // Папку могли переименовать — берём свежую из хранилища.
        final current = folder == null ? null : store.folderById(folder!.id);
        return Scaffold(
          // Клавиатура открывается на экране правки, а не здесь: без этого
          // кнопки «уезжали» вверх вместе с ней и оставались там.
          resizeToAvoidBottomInset: false,
          // На первом экране шапка общая — у приложения.
          appBar: folder == null
              ? null
              : AppBar(title: Text(current?.name ?? folder!.name)),
          body: _body(context, l10n),
          // Слева — настройки квестов, справа — «+».
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FloatingActionButton.small(
                      key: const Key('quest_search'),
                      heroTag: null,
                      tooltip: l10n.questSearch,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => QuestSearchPage(store: store),
                        ),
                      ),
                      child: const Icon(Icons.search),
                    ),
                    FloatingActionButton.small(
                      key: const Key('quest_settings'),
                      heroTag: null,
                      tooltip: l10n.questSettings,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              QuestSettingsPage(settings: _settings),
                        ),
                      ),
                      child: const Icon(Icons.tune),
                    ),
                  ],
                ),
                FloatingActionButton(
                  key: const Key('quest_add'),
                  heroTag: null,
                  onPressed: () => _add(context),
                  tooltip: l10n.addQuest,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n) {
    final folders = store.foldersIn(folder?.id);
    final all = store.questsIn(_folderId);
    final quests = _settings.arrange(all);
    final hidden = all.length - quests.length;
    if (folders.isEmpty && all.isEmpty) {
      return Center(
        child: Text(
          folder == null ? l10n.questsEmpty : l10n.noQuestsYet,
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
      );
    }
    return ReorderableListView.builder(
      // Отступ снизу, чтобы кнопка «+» не закрывала последний квест.
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: folders.length,
      onReorderItem: (from, to) => store.moveFolderIn(folder?.id, from, to),
      itemBuilder: (context, index) =>
          _folderTile(context, l10n, folders[index]),
      footer: Column(
        children: [
          for (final quest in quests) _questCard(context, l10n, quest),
          if (hidden > 0)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.questsCompletedHidden(hidden),
                key: const Key('quests_hidden'),
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Папки
  // ─────────────────────────────────────────────

  Widget _folderTile(
    BuildContext context,
    AppLocalizations l10n,
    QuestFolder child,
  ) {
    final questCount = store.questCount(child.id);
    final doneCount = store.completedCount(child.id);
    final nested = store.foldersIn(child.id).length;
    return ListTile(
      key: ValueKey(child.id),
      leading: const Icon(Icons.folder),
      title: Text(child.name),
      subtitle: Text(
        [
          if (nested > 0) l10n.folderCount(nested),
          l10n.questCount(questCount),
          if (doneCount > 0) l10n.questsDone(doneCount),
        ].join(' · '),
      ),
      trailing: PopupMenuButton<String>(
        key: Key('quest_folder_menu_${child.id}'),
        onSelected: (value) {
          switch (value) {
            case 'edit':
              _renameFolder(context, child);
            case 'move':
              _moveFolder(context, child);
            case 'delete':
              _deleteFolder(context, child);
          }
        },
        itemBuilder: (context) => [
          _menuItem('edit', Icons.edit, l10n.edit),
          _menuItem('move', Icons.drive_file_move_outlined, l10n.questMove),
          _menuItem('delete', Icons.delete, l10n.delete, danger: true),
        ],
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) =>
              QuestFolderPage(store: store, folder: child, settings: settings),
        ),
      ),
    );
  }

  Future<String?> _askName(
    BuildContext context, {
    required String title,
    String initial = '',
  }) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          key: const Key('quest_folder_name'),
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.folderName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _addFolder(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final name = await _askName(context, title: l10n.newFolder);
    if (name != null && name.isNotEmpty) {
      store.addFolder(name, parentId: folder?.id);
    }
  }

  Future<void> _renameFolder(BuildContext context, QuestFolder child) async {
    final l10n = AppLocalizations.of(context)!;
    final name = await _askName(
      context,
      title: l10n.editFolder,
      initial: child.name,
    );
    if (name != null && name.isNotEmpty) store.renameFolder(child.id, name);
  }

  Future<void> _deleteFolder(BuildContext context, QuestFolder child) async {
    final l10n = AppLocalizations.of(context)!;
    final hasNested = store.foldersIn(child.id).isNotEmpty;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteFolderTitle),
        content: Text(
          hasNested ? l10n.deleteFolderNestedMessage : l10n.deleteFolderMessage,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirm == true) store.deleteFolder(child.id);
  }

  // ─────────────────────────────────────────────
  // Квесты
  // ─────────────────────────────────────────────

  /// «+»: новый квест или новая папка здесь же.
  Future<void> _add(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('quest_new_quest'),
              leading: const Icon(Icons.task_alt),
              title: Text(l10n.newQuest),
              onTap: () => Navigator.pop(sheetContext, 'quest'),
            ),
            ListTile(
              key: const Key('quest_new_folder'),
              leading: const Icon(Icons.create_new_folder_outlined),
              title: Text(l10n.newFolder),
              onTap: () => Navigator.pop(sheetContext, 'folder'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    switch (choice) {
      case 'quest':
        await _addQuest(context);
      case 'folder':
        await _addFolder(context);
    }
  }

  Future<void> _addQuest(BuildContext context) async {
    final result = await Navigator.push<Quest>(
      context,
      MaterialPageRoute(
        builder: (context) => QuestEditPage(
          quest: Quest(
            id: QuestsStore.generateId(),
            title: '',
            folderId: _folderId,
            priority: _settings.defaultPriority,
            createdAt: DateTime.now(),
          ),
          knownTags: store.allTags,
          store: store,
        ),
      ),
    );
    if (result != null) store.addQuest(result);
  }

  Future<void> _editQuest(BuildContext context, Quest quest) async {
    final result = await Navigator.push<Quest>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            QuestEditPage(quest: quest, knownTags: store.allTags, store: store),
      ),
    );
    if (result != null) {
      store.updateQuest(result.copyWith(updatedAt: DateTime.now()));
    }
  }

  /// «Переместить…» у папки: куда угодно, кроме неё самой и вложенных.
  /// Вложенные папки и квесты переезжают вместе с ней.
  Future<void> _moveFolder(BuildContext context, QuestFolder child) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final current = store.folderById(child.id)?.parentId ?? Quest.rootFolderId;
    final target = await pickQuestFolder(
      context,
      store,
      current: current,
      exclude: store.folderWithNested(child.id),
      title: l10n.questMoveFolderTitle,
    );
    if (target == null || target == current) return;
    store.moveFolderTo(child.id, target == Quest.rootFolderId ? null : target);
    final name = target == Quest.rootFolderId
        ? l10n.questsWithoutFolder
        : store.folderPath(target);
    messenger.showSnackBar(SnackBar(content: Text(l10n.questMoved(name))));
  }

  /// «Переместить…»: выбор папки, перенос и подсказка, куда.
  Future<void> _moveQuest(BuildContext context, Quest quest) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final target = await pickQuestFolder(
      context,
      store,
      current: quest.folderId,
    );
    if (target == null || target == quest.folderId) return;
    store.moveQuest(quest.id, target);
    final name = target == Quest.rootFolderId
        ? l10n.questsWithoutFolder
        : store.folderPath(target);
    messenger.showSnackBar(SnackBar(content: Text(l10n.questMoved(name))));
  }

  Future<void> _deleteQuest(BuildContext context, Quest quest) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteQuestTitle),
        content: Text(l10n.cannotUndo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirm == true) store.deleteQuest(quest.id);
  }

  /// Галочка «Выполнено» прямо в списке — сохраняется сразу.
  Future<void> _toggleCompleted(BuildContext context, Quest quest) async {
    if (!quest.isCompleted) {
      final blockers = store.unfinishedBlockers(quest);
      if (blockers.isNotEmpty &&
          !await askCompleteDespiteBlockers(context, blockers)) {
        return;
      }
    }
    store.updateQuest(
      quest.copyWith(
        isCompleted: !quest.isCompleted,
        updatedAt: DateTime.now(),
      ),
    );
  }

  static Color _priorityColor(QuestPriority priority) => switch (priority) {
    QuestPriority.high => Colors.red,
    QuestPriority.medium => Colors.orange,
    QuestPriority.low => Colors.green,
  };

  static String _priorityText(QuestPriority priority, AppLocalizations l10n) =>
      switch (priority) {
        QuestPriority.high => l10n.priorityHigh,
        QuestPriority.medium => l10n.priorityMedium,
        QuestPriority.low => l10n.priorityLow,
      };

  Widget _questCard(BuildContext context, AppLocalizations l10n, Quest quest) {
    final priorityColor = _priorityColor(quest.priority);
    final grey = Colors.grey.shade600;
    return Card(
      key: Key('quest_${quest.id}'),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Checkbox(
          value: quest.isCompleted,
          activeColor: priorityColor,
          side: BorderSide(color: priorityColor, width: 2),
          onChanged: (_) => _toggleCompleted(context, quest),
        ),
        title: Text(
          quest.title.isEmpty ? l10n.untitled : quest.title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            decoration: quest.isCompleted ? TextDecoration.lineThrough : null,
            color: quest.isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (_settings.showNumber && quest.number != null)
                  Text(
                    quest.code,
                    key: Key('quest_code_${quest.id}'),
                    style: TextStyle(
                      fontSize: 12,
                      color: grey,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _priorityText(quest.priority, l10n),
                    style: TextStyle(
                      fontSize: 12,
                      color: priorityColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (store.unfinishedBlockers(quest).isNotEmpty)
                  Icon(
                    Icons.lock_outline,
                    key: Key('quest_blocked_${quest.id}'),
                    size: 16,
                    color: Colors.orange,
                  ),
                if (quest.dueDate != null) _dueChip(context, l10n, quest),
                if (_settings.showTags)
                  for (final tag in quest.tags)
                    Text(
                      '#$tag',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
              ],
            ),
            if (quest.checklist.isNotEmpty)
              QuestCardChecklist(
                key: ValueKey('quest_checklist_${quest.id}'),
                quest: quest,
                onChanged: (checklist, complete) => store.updateQuest(
                  quest.copyWith(
                    checklist: checklist,
                    isCompleted: complete ? true : null,
                    updatedAt: DateTime.now(),
                  ),
                ),
              ),
            if (quest.notes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                quest.notes,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: grey),
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _editQuest(context, quest);
              case 'move':
                _moveQuest(context, quest);
              case 'delete':
                _deleteQuest(context, quest);
            }
          },
          itemBuilder: (context) => [
            _menuItem('edit', Icons.edit, l10n.edit),
            _menuItem('move', Icons.drive_file_move_outlined, l10n.questMove),
            _menuItem('delete', Icons.delete, l10n.delete, danger: true),
          ],
        ),
        onTap: () => _editQuest(context, quest),
      ),
    );
  }

  /// Срок в карточке: красный — просрочен, оранжевый — сегодня.
  Widget _dueChip(BuildContext context, AppLocalizations l10n, Quest quest) {
    final overdue = quest.isOverdue();
    final today = quest.isDueToday();
    final color = overdue
        ? Colors.red
        : today
        ? Colors.orange
        : Colors.grey.shade600;
    final date = formatQuestDay(quest.dueDate!, l10n.localeName);
    final text = overdue
        ? '$date · ${l10n.questOverdue}'
        : today
        ? l10n.questDueToday
        : date;
    return Row(
      key: Key('quest_due_${quest.id}'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.event_outlined, size: 14, color: color),
        const SizedBox(width: 2),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: overdue || today ? FontWeight.w600 : null,
          ),
        ),
      ],
    );
  }

  static PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String label, {
    bool danger = false,
  }) => PopupMenuItem(
    value: value,
    child: Row(
      children: [
        Icon(icon, size: 20, color: danger ? Colors.red : null),
        const SizedBox(width: 12),
        Text(label, style: danger ? const TextStyle(color: Colors.red) : null),
      ],
    ),
  );
}
