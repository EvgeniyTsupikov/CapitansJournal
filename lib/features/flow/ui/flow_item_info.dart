// lib/features/flow/ui/flow_item_info.dart
//
// «Подробности» элемента «Потока»: для задачи-квеста — карточка квеста,
// для рутины, комплекса и упражнения — название, вид, день, статус и шаги.
// Только чтение.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/flow/data/flow_store.dart';
import 'package:flutter_test_logger/features/flow/models/flow_item.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

Future<void> showFlowItemInfo(
  BuildContext context,
  FlowStore flow,
  FlowItem item,
) {
  final l10n = AppLocalizations.of(context)!;
  final label = Theme.of(context).textTheme.labelLarge;
  final kind = item.isExercise
      ? l10n.flowKindExercise
      : item.complexId != null
      ? l10n.flowKindComplex
      : item.routineId != null
      ? l10n.flowKindRoutine
      : l10n.flowKindTask;
  final doneAt = flow.doneAtOf(item);
  final status = !flow.isDone(item)
      ? l10n.flowInfoNotDone
      : doneAt == null
      ? l10n.questDone
      : l10n.flowInfoDoneAt(formatTime(doneAt));
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(flow.titleOf(item)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(kind, style: label),
            const SizedBox(height: 8),
            Text(l10n.flowInfoDay(item.day)),
            Text(status),
            if (item.steps.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.flowInfoSteps, style: label),
              for (final step in item.steps)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('• $step'),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}
