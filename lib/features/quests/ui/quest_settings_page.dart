// lib/features/quests/ui/quest_settings_page.dart
//
// «Настройки квестов» — открываются кнопкой внизу слева во вкладке
// «Квесты» и в папках. Изменения применяются сразу.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/quests/data/quest_settings.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class QuestSettingsPage extends StatelessWidget {
  const QuestSettingsPage({super.key, required this.settings});

  final QuestSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final grey = TextStyle(color: Colors.grey.shade600);
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.questSettings)),
        body: ListView(
          children: [
            SwitchListTile(
              key: const Key('quest_settings_show_completed'),
              title: Text(l10n.questShowCompleted),
              subtitle: Text(l10n.questShowCompletedHint),
              value: settings.showCompleted,
              onChanged: (v) => settings.update((s) => s.showCompleted = v),
            ),
            SwitchListTile(
              key: const Key('quest_settings_completed_last'),
              title: Text(l10n.questCompletedLast),
              value: settings.completedLast,
              onChanged: settings.showCompleted
                  ? (v) => settings.update((s) => s.completedLast = v)
                  : null,
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(l10n.questOrder, style: grey),
            ),
            RadioGroup<QuestOrder>(
              groupValue: settings.order,
              onChanged: (v) {
                if (v != null) settings.update((s) => s.order = v);
              },
              child: Column(
                children: [
                  for (final order in QuestOrder.values)
                    RadioListTile<QuestOrder>(
                      key: Key('quest_settings_order_${order.name}'),
                      value: order,
                      title: Text(switch (order) {
                        QuestOrder.added => l10n.questOrderAdded,
                        QuestOrder.newest => l10n.questOrderNewest,
                        QuestOrder.priority => l10n.questOrderPriority,
                        QuestOrder.due => l10n.questOrderDue,
                      }),
                    ),
                ],
              ),
            ),
            const Divider(),
            SwitchListTile(
              key: const Key('quest_settings_show_number'),
              title: Text(l10n.questShowNumber),
              value: settings.showNumber,
              onChanged: (v) => settings.update((s) => s.showNumber = v),
            ),
            SwitchListTile(
              key: const Key('quest_settings_show_tags'),
              title: Text(l10n.questShowTags),
              value: settings.showTags,
              onChanged: (v) => settings.update((s) => s.showTags = v),
            ),
            SwitchListTile(
              key: const Key('quest_settings_encrypt_photos'),
              title: Text(l10n.questEncryptPhotos),
              subtitle: Text(l10n.questEncryptPhotosHint),
              value: settings.encryptPhotos,
              onChanged: (v) => settings.update((s) => s.encryptPhotos = v),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(l10n.questDefaultPriority, style: grey),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: SegmentedButton<QuestPriority>(
                key: const Key('quest_settings_priority'),
                segments: [
                  ButtonSegment(
                    value: QuestPriority.low,
                    label: Text(l10n.priorityLow),
                  ),
                  ButtonSegment(
                    value: QuestPriority.medium,
                    label: Text(l10n.priorityMedium),
                  ),
                  ButtonSegment(
                    value: QuestPriority.high,
                    label: Text(l10n.priorityHigh),
                  ),
                ],
                selected: {settings.defaultPriority},
                onSelectionChanged: (v) =>
                    settings.update((s) => s.defaultPriority = v.first),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
