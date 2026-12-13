// lib/features/archive/ui/quest_preview_dialog.dart
//
// Просмотр квеста из архива (выполненного или ещё активного): даты создания
// и завершения, приоритет, заметки и чеклист.
// Только чтение — изменить квест можно во вкладке «Квесты».

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_dates.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// [onEdit] — если задан, в окне есть кнопка «Править»: окно закрывается и
/// вызывается [onEdit].
Future<void> showQuestPreview(
  BuildContext context,
  Quest quest, {
  VoidCallback? onEdit,
}) {
  final l10n = AppLocalizations.of(context)!;
  final label = Theme.of(context).textTheme.labelLarge;

  String priorityText(QuestPriority p) => switch (p) {
    QuestPriority.high => l10n.priorityHigh,
    QuestPriority.medium => l10n.priorityMedium,
    QuestPriority.low => l10n.priorityLow,
  };

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(quest.title.isEmpty ? l10n.untitled : quest.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (quest.number != null) ...[
              Text(quest.code, style: label),
              const SizedBox(height: 4),
            ],
            Row(
              children: [
                Icon(
                  quest.isCompleted
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: quest.isCompleted ? Colors.green : Colors.grey,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  !quest.isCompleted
                      ? l10n.questActive
                      : quest.completedAt == null
                      ? l10n.questDone
                      : l10n.questCompletedOn(
                          formatQuestDay(quest.completedAt!, l10n.localeName),
                        ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.questCreatedOn(
                formatQuestDay(quest.createdAt, l10n.localeName),
              ),
            ),
            if (quest.dueDate != null) ...[
              const SizedBox(height: 12),
              Text(l10n.questDue, style: label),
              Text(formatQuestDay(quest.dueDate!, l10n.localeName)),
            ],
            const SizedBox(height: 12),
            Text(l10n.priority, style: label),
            Text(priorityText(quest.priority)),
            if (quest.tags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.questTags, style: label),
              Text(quest.tags.map((t) => '#$t').join(' ')),
            ],
            if (quest.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.questNotes, style: label),
              Text(quest.notes),
            ],
            if (quest.checklist.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.checklist, style: label),
              for (final item in quest.checklist)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        item.isCompleted
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item.text)),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        if (onEdit != null)
          TextButton(
            key: const Key('quest_preview_edit'),
            onPressed: () {
              Navigator.pop(dialogContext);
              onEdit();
            },
            child: Text(l10n.edit),
          ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}
