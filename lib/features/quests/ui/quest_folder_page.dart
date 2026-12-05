// lib/features/quests/ui/quest_folder_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest_folder.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_edit_page.dart';

class QuestFolderPage extends StatefulWidget {
  final QuestFolder folder;
  final List<Quest> quests;
  final Function(List<Quest>) onQuestsChanged;

  const QuestFolderPage({
    super.key,
    required this.folder,
    required this.quests,
    required this.onQuestsChanged,
  });

  @override
  State<QuestFolderPage> createState() => _QuestFolderPageState();
}

class _QuestFolderPageState extends State<QuestFolderPage> {
  late List<Quest> _quests;

  @override
  void initState() {
    super.initState();
    _quests = List.from(widget.quests);
  }

  void _saveQuests() {
    widget.onQuestsChanged(_quests);
  }

  void _addQuest() async {
    final newQuest = Quest(
      id: QuestsStore.generateId(),
      title: '',
      folderId: widget.folder.id,
      createdAt: DateTime.now(),
    );

    final result = await Navigator.push<Quest>(
      context,
      MaterialPageRoute(
        builder: (context) => QuestEditPage(quest: newQuest),
      ),
    );

    if (result != null) {
      setState(() {
        _quests.add(result);
      });
      _saveQuests();
    }
  }

  void _editQuest(Quest quest) async {
    final index = _quests.indexWhere((q) => q.id == quest.id);
    if (index == -1) return;

    final result = await Navigator.push<Quest>(
      context,
      MaterialPageRoute(
        builder: (context) => QuestEditPage(quest: quest),
      ),
    );

    if (result != null) {
      setState(() {
        _quests[index] = result.copyWith(updatedAt: DateTime.now());
      });
      _saveQuests();
    }
  }

  void _deleteQuest(Quest quest) async {
    final l10n = AppLocalizations.of(context)!;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteQuestTitle),
        content: Text(
          l10n.cannotUndo,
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
      setState(() {
        _quests.removeWhere((q) => q.id == quest.id);
      });
      _saveQuests();
    }
  }

  /// Галочка «Выполнено» прямо в списке — сохраняется сразу.
  void _toggleCompleted(Quest quest) {
    final index = _quests.indexWhere((q) => q.id == quest.id);
    if (index == -1) return;
    setState(() {
      _quests[index] = quest.copyWith(
        isCompleted: !quest.isCompleted,
        updatedAt: DateTime.now(),
      );
    });
    _saveQuests();
  }

  Color _getPriorityColor(QuestPriority priority) {
    switch (priority) {
      case QuestPriority.high:
        return Colors.red;
      case QuestPriority.medium:
        return Colors.orange;
      case QuestPriority.low:
        return Colors.green;
    }
  }

  String _getPriorityText(QuestPriority priority, AppLocalizations l10n) {
    switch (priority) {
      case QuestPriority.high:
        return l10n.priorityHigh;
      case QuestPriority.medium:
        return l10n.priorityMedium;
      case QuestPriority.low:
        return l10n.priorityLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.folder.name),
      ),
      body: _quests.isEmpty
          ? Center(
              child: Text(
                l10n.noQuestsYet,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            )
          : ListView.builder(
              itemCount: _quests.length,
              itemBuilder: (context, index) {
                final quest = _quests[index];
                final priorityColor = _getPriorityColor(quest.priority);
                final checklistProgress = quest.checklistProgress;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: Checkbox(
                      value: quest.isCompleted,
                      activeColor: priorityColor,
                      side: BorderSide(color: priorityColor, width: 2),
                      onChanged: (_) => _toggleCompleted(quest),
                    ),
                    title: Text(
                      quest.title.isEmpty ? l10n.untitled : quest.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        decoration: quest.isCompleted ||
                                (quest.checklist.isNotEmpty &&
                                    checklistProgress == 1.0)
                            ? TextDecoration.lineThrough
                            : null,
                        color: quest.isCompleted ? Colors.grey : null,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: priorityColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _getPriorityText(quest.priority, l10n),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: priorityColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (quest.checklist.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Text(
                                '${(checklistProgress * 100).toInt()}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (quest.notes.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            quest.notes,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        switch (value) {
                          case 'edit':
                            _editQuest(quest);
                            break;
                          case 'delete':
                            _deleteQuest(quest);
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
                    onTap: () => _editQuest(quest),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addQuest,
        tooltip: l10n.addQuest,
        child: const Icon(Icons.add),
      ),
    );
  }
}
