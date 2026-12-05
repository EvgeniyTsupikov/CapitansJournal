// lib/features/quests/ui/quest_edit_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class QuestEditPage extends StatefulWidget {
  final Quest quest;

  const QuestEditPage({super.key, required this.quest});

  @override
  State<QuestEditPage> createState() => _QuestEditPageState();
}

class _QuestEditPageState extends State<QuestEditPage> {
  late TextEditingController _titleController;
  late TextEditingController _notesController;
  late QuestPriority _priority;
  late List<QuestChecklistItem> _checklist;
  late bool _isCompleted;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.quest.title);
    _notesController = TextEditingController(text: widget.quest.notes);
    _priority = widget.quest.priority;
    _checklist = List.from(widget.quest.checklist);
    _isCompleted = widget.quest.isCompleted;
  }

  /// Есть ли изменения относительно открытого квеста.
  bool get _hasChanges {
    final q = widget.quest;
    if (_titleController.text.trim() != q.title.trim() ||
        _notesController.text.trim() != q.notes.trim() ||
        _priority != q.priority ||
        _isCompleted != q.isCompleted ||
        _checklist.length != q.checklist.length) {
      return true;
    }
    for (var i = 0; i < _checklist.length; i++) {
      final a = _checklist[i];
      final b = q.checklist[i];
      if (a.id != b.id || a.text != b.text || a.isCompleted != b.isCompleted) {
        return true;
      }
    }
    return false;
  }

  /// Выход назад с несохранёнными изменениями: сохранить, выйти без
  /// сохранения или остаться.
  Future<void> _confirmExit() async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showDialog<_ExitChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.unsavedChangesTitle),
        content: Text(l10n.unsavedChangesMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _ExitChoice.stay),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _ExitChoice.discard),
            child: Text(l10n.discard),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _ExitChoice.save),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _ExitChoice.save:
        _save();
      case _ExitChoice.discard:
        Navigator.pop(context);
      case _ExitChoice.stay:
      case null:
        break;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addChecklistItem() {
    final l10n = AppLocalizations.of(context)!;

    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.addChecklistItem),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.itemText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  _checklist.add(
                    QuestChecklistItem(
                      id: QuestsStore.generateId(),
                      text: controller.text.trim(),
                    ),
                  );
                });
                Navigator.pop(context);
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _toggleChecklistItem(int index) {
    setState(() {
      _checklist[index] = _checklist[index].copyWith(
        isCompleted: !_checklist[index].isCompleted,
      );
    });
  }

  void _editChecklistItem(int index) {
    final l10n = AppLocalizations.of(context)!;
    final item = _checklist[index];

    final controller = TextEditingController(text: item.text);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.editChecklistItem),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.itemText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  _checklist[index] = item.copyWith(
                    text: controller.text.trim(),
                  );
                });
                Navigator.pop(context);
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _deleteChecklistItem(int index) {
    setState(() {
      _checklist.removeAt(index);
    });
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;

    // Разрешаем сохранение даже с пустым названием
    final updatedQuest = widget.quest.copyWith(
      title: _titleController.text.trim().isEmpty
          ? l10n.untitled
          : _titleController.text.trim(),
      notes: _notesController.text.trim(),
      priority: _priority,
      checklist: _checklist,
      isCompleted: _isCompleted,
      updatedAt: DateTime.now(),
    );

    Navigator.pop(context, updatedQuest);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope<Quest>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_hasChanges) {
          _confirmExit();
        } else {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.editQuest),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.check),
              label: Text(l10n.save),
              onPressed: _save,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Название
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: l10n.questTitle,
                  border: const OutlineInputBorder(),
                ),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.questDone),
                value: _isCompleted,
                onChanged: (value) =>
                    setState(() => _isCompleted = value ?? false),
              ),
              const SizedBox(height: 8),

              // Приоритет
              Text(
                l10n.priority,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<QuestPriority>(
                segments: [
                  ButtonSegment(
                    value: QuestPriority.low,
                    label: Text(l10n.priorityLow),
                    icon: Icon(
                      Icons.arrow_downward,
                      color: _getPriorityColor(QuestPriority.low),
                    ),
                  ),
                  ButtonSegment(
                    value: QuestPriority.medium,
                    label: Text(l10n.priorityMedium),
                    icon: Icon(
                      Icons.remove,
                      color: _getPriorityColor(QuestPriority.medium),
                    ),
                  ),
                  ButtonSegment(
                    value: QuestPriority.high,
                    label: Text(l10n.priorityHigh),
                    icon: Icon(
                      Icons.arrow_upward,
                      color: _getPriorityColor(QuestPriority.high),
                    ),
                  ),
                ],
                selected: {_priority},
                onSelectionChanged: (Set<QuestPriority> newSelection) {
                  setState(() {
                    _priority = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Заметки
              Text(
                l10n.questNotes,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: l10n.enterNotes,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // Чеклист
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.checklist,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addChecklistItem,
                    tooltip: l10n.addItem,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_checklist.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.noChecklistItems,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                )
              else
                ..._checklist.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Checkbox(
                        value: item.isCompleted,
                        onChanged: (_) => _toggleChecklistItem(index),
                      ),
                      title: Text(
                        item.text,
                        style: TextStyle(
                          decoration: item.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: item.isCompleted ? Colors.grey : null,
                        ),
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          switch (value) {
                            case 'edit':
                              _editChecklistItem(index);
                              break;
                            case 'delete':
                              _deleteChecklistItem(index);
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
                                const Icon(
                                  Icons.delete,
                                  size: 20,
                                  color: Colors.red,
                                ),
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
                    ),
                  );
                }),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _save,
          icon: const Icon(Icons.check),
          label: Text(l10n.save),
        ),
      ),
    );
  }
}

enum _ExitChoice { save, discard, stay }
