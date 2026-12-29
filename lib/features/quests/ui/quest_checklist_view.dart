// lib/features/quests/ui/quest_checklist_view.dart
//
// Подзадачи (чеклист) квеста в карточке списка: «3/5» с полоской
// прогресса; нажатие раскрывает пункты, их можно отметить, не открывая
// редактор. Когда отмечен последний пункт, предлагается отметить
// выполненным и сам квест.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/models/quest_checklist_item.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// «Все подзадачи выполнены — отметить квест выполненным?»
Future<bool> askCompleteQuest(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.questAllStepsDoneTitle),
      content: Text(l10n.questAllStepsDoneMessage),
      actions: [
        TextButton(
          key: const Key('quest_complete_no'),
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.questNotYet),
        ),
        TextButton(
          key: const Key('quest_complete_yes'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.questMarkDone),
        ),
      ],
    ),
  );
  return yes ?? false;
}

/// «Квест ждёт других квестов — всё равно отметить выполненным?»
Future<bool> askCompleteDespiteBlockers(
  BuildContext context,
  List<Quest> blockers,
) async {
  final l10n = AppLocalizations.of(context)!;
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      key: const Key('quest_blocked_dialog'),
      title: Text(l10n.questBlockedTitle),
      content: Text(
        '${l10n.questBlockedMessage}\n\n'
        '${blockers.map((q) => '• ${q.title}').join('\n')}',
      ),
      actions: [
        TextButton(
          key: const Key('quest_blocked_no'),
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(l10n.questNotYet),
        ),
        TextButton(
          key: const Key('quest_blocked_yes'),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(l10n.questMarkDone),
        ),
      ],
    ),
  );
  return yes ?? false;
}

/// Отметили последний пункт: до правки были невыполненные, после — нет,
/// а сам квест ещё не выполнен.
bool justFinishedChecklist(
  List<QuestChecklistItem> before,
  List<QuestChecklistItem> after,
  bool questCompleted,
) =>
    !questCompleted &&
    after.isNotEmpty &&
    after.every((i) => i.isCompleted) &&
    before.any((i) => !i.isCompleted);

class QuestCardChecklist extends StatefulWidget {
  final Quest quest;

  /// Пункт отмечен или снят: новый чеклист и, если пользователь
  /// согласился, «квест выполнен».
  final void Function(List<QuestChecklistItem> checklist, bool complete)
  onChanged;

  const QuestCardChecklist({
    super.key,
    required this.quest,
    required this.onChanged,
  });

  @override
  State<QuestCardChecklist> createState() => _QuestCardChecklistState();
}

class _QuestCardChecklistState extends State<QuestCardChecklist> {
  bool _expanded = false;

  Future<void> _toggle(int index) async {
    final quest = widget.quest;
    final before = quest.checklist;
    final after = [
      for (var i = 0; i < before.length; i++)
        i == index
            ? before[i].copyWith(isCompleted: !before[i].isCompleted)
            : before[i],
    ];
    var complete = false;
    if (justFinishedChecklist(before, after, quest.isCompleted)) {
      complete = await askCompleteQuest(context);
    }
    widget.onChanged(after, complete);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final quest = widget.quest;
    final items = quest.checklist;
    final done = items.where((i) => i.isCompleted).length;
    final grey = Colors.grey.shade600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          key: Key('quest_progress_${quest.id}'),
          borderRadius: BorderRadius.circular(4),
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(Icons.checklist, size: 16, color: grey),
                const SizedBox(width: 4),
                Text(
                  '$done/${items.length}',
                  semanticsLabel: l10n.questStepsProgress(done, items.length),
                  style: TextStyle(fontSize: 12, color: grey),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: items.isEmpty ? 0 : done / items.length,
                      minHeight: 4,
                    ),
                  ),
                ),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: grey,
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          for (var i = 0; i < items.length; i++)
            InkWell(
              key: Key('quest_step_${items[i].id}'),
              onTap: () => _toggle(i),
              child: Row(
                children: [
                  Checkbox(
                    value: items[i].isCompleted,
                    visualDensity: VisualDensity.compact,
                    onChanged: (_) => _toggle(i),
                  ),
                  Expanded(
                    child: Text(
                      items[i].text,
                      style: TextStyle(
                        decoration: items[i].isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: items[i].isCompleted ? Colors.grey : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
