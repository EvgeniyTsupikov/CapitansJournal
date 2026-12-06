// lib/features/quests/ui/quests_page.dart
//
// Вкладка «Квесты»: список папок, создание, переименование, удаление,
// перетаскивание. Данные — QuestsStore.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/core/storage/data_restored.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_folder_page.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class QuestsPage extends StatefulWidget {
  /// Хранилище квестов; по умолчанию экран создаёт своё.
  final QuestsStore? store;

  const QuestsPage({super.key, this.store});

  @override
  State<QuestsPage> createState() => _QuestsPageState();
}

class _QuestsPageState extends State<QuestsPage> {
  late final QuestsStore _store = widget.store ?? QuestsStore();

  @override
  void initState() {
    super.initState();
    _store.addListener(_rebuild);
    _store.load();
    dataRestored.addListener(_reload);
  }

  void _reload() => _store.load();

  @override
  void dispose() {
    dataRestored.removeListener(_reload);
    _store.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _addFolder() async {
    final l10n = AppLocalizations.of(context)!;

    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.newFolder),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.folderName,
          ),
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

    if (result != null && result.isNotEmpty) {
      _store.addFolder(result);
    }
  }

  void _editFolder(QuestFolder folder) async {
    final l10n = AppLocalizations.of(context)!;

    final controller = TextEditingController(text: folder.name);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.editFolder),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.folderName,
          ),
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

    if (result != null && result.isNotEmpty) {
      _store.renameFolder(folder.id, result);
    }
  }

  void _deleteFolder(QuestFolder folder) async {
    final l10n = AppLocalizations.of(context)!;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteFolderTitle),
        content: Text(
          l10n.deleteFolderMessage,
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

    if (confirm == true) {
      _store.deleteFolder(folder.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Без своей шапки: вкладка показывается под общей шапкой приложения.
    return Scaffold(
      body: _store.folders.isEmpty
          ? Center(
              child: Text(
                l10n.noFoldersYet,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            )
          : ReorderableListView.builder(
              itemCount: _store.folders.length,
              onReorderItem: _store.moveFolder,
              itemBuilder: (context, index) {
                final folder = _store.folders[index];
                final questCount = _store.questCount(folder.id);
                final doneCount = _store.completedCount(folder.id);

                return ListTile(
                  key: ValueKey(folder.id),
                  leading: const Icon(Icons.folder),
                  title: Text(folder.name),
                  subtitle: Text(
                    doneCount == 0
                        ? l10n.questCount(questCount)
                        : '${l10n.questCount(questCount)} · ${l10n.questsDone(doneCount)}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _editFolder(folder);
                          break;
                        case 'delete':
                          _deleteFolder(folder);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit, size: 20),
                            const SizedBox(width: 12),
                            Text(l10n.edit),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete, size: 20, color: Colors.red),
                            const SizedBox(width: 12),
                            Text(
                              l10n.delete,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  onTap: () async {
                    // Загружаем актуальные данные перед переходом
                    await _store.load();
                    if (context.mounted) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuestFolderPage(
                            folder: folder,
                            quests: _store.questsIn(folder.id),
                            onQuestsChanged: (updatedQuests) =>
                                _store.replaceQuestsIn(folder.id, updatedQuests),
                          ),
                        ),
                      ).then((_) => _store.load());
                    }
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addFolder,
        tooltip: l10n.addFolder,
        child: const Icon(Icons.add),
      ),
    );
  }
}

