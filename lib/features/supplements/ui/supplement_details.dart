// lib/features/supplements/ui/supplement_details.dart
//
// Окно вещества (нажатие в Архив → «БАДы»): название, категория, другие
// названия, доза по умолчанию, сколько раз принималось, первый и
// последний приём, сколько всего (по единицам). Нажатие на число приёмов —
// список приёмов с датами (новые сверху), нажатие на приём — сама запись.
// «Настройки» в окне — правка вещества (то же, что долгое нажатие).

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/notes/ui/day_section.dart';
import 'package:flutter_test_logger/features/supplements/data/intake_matcher.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// «400 мг», «? мг» — доза приёма.
String intakeDose(Intake intake) {
  final amount = intake.amount;
  return '${amount == null ? '?' : formatDose(amount)} ${intake.unit}'.trim();
}

/// Сколько всего по единицам: «2,4 г; 3 капс». Приёмы без дозы не
/// считаются.
String intakeTotals(List<Intake> intakes) {
  final byUnit = <String, double>{};
  for (final i in intakes) {
    if (i.amount case final amount?) {
      byUnit[i.unit] = (byUnit[i.unit] ?? 0) + amount;
    }
  }
  return [
    for (final MapEntry(key: unit, value: sum) in byUnit.entries)
      '${formatDose(sum)} $unit'.trim(),
  ].join('; ');
}

/// Окно вещества; true — нажали «Настройки».
Future<bool> showSupplementDetails(
  BuildContext context, {
  required Supplement supplement,
  required String? categoryName,
  required List<Intake> intakes,
  NoteActions? actions,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final grey = TextStyle(color: Colors.grey.shade600);
  final totals = intakeTotals(intakes);
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('supplement_details'),
      title: Text(supplement.name),
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (categoryName != null)
              Text(l10n.supplementCategoryOf(categoryName), style: grey),
            if (supplement.aliases.isNotEmpty)
              Text(
                l10n.supplementOtherNames(supplement.aliases.join(', ')),
                style: grey,
              ),
            if (supplement.dose case final dose?)
              Text(
                l10n.supplementDefaultDose(
                  '${formatDose(dose)} ${supplement.unit}'.trim(),
                ),
                style: grey,
              ),
            const SizedBox(height: 8),
            if (intakes.isEmpty)
              Text(l10n.supplementNoIntakes)
            else ...[
              ListTile(
                key: const Key('supplement_intakes'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_note),
                title: Text(
                  l10n.supplementIntakes(intakes.length),
                  style: TextStyle(
                    color: Theme.of(dialogContext).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(l10n.supplementShowIntakes),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(dialogContext).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SupplementIntakesPage(
                      supplement: supplement,
                      intakes: intakes,
                      actions: actions,
                    ),
                  ),
                ),
              ),
              Text(l10n.supplementFirstIntake(formatDateTime(intakes.last.at))),
              Text(l10n.supplementLastIntake(formatDateTime(intakes.first.at))),
              if (totals.isNotEmpty) Text(l10n.supplementTotal(totals)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          key: const Key('supplement_settings'),
          onPressed: () => Navigator.pop(dialogContext, true),
          icon: const Icon(Icons.settings_outlined),
          label: Text(l10n.supplementSettings),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Приёмы вещества: дата и время, доза; нажатие — запись.
class SupplementIntakesPage extends StatelessWidget {
  const SupplementIntakesPage({
    super.key,
    required this.supplement,
    required this.intakes,
    this.actions,
  });

  final Supplement supplement;

  /// Новые сверху.
  final List<Intake> intakes;
  final NoteActions? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${supplement.name} · ${l10n.supplementIntakes(intakes.length)}',
        ),
      ),
      body: ListView.builder(
        itemCount: intakes.length,
        itemBuilder: (context, index) {
          final intake = intakes[index];
          return ListTile(
            key: Key('intake_$index'),
            leading: const Icon(Icons.medication_outlined),
            title: Text(formatDateTime(intake.at)),
            subtitle: Text(
              intake.fromDefault
                  ? '${intakeDose(intake)} · ${l10n.supplementFromDefault}'
                  : intakeDose(intake),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    NoteViewPage(note: intake.note, actions: actions),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Одна запись целиком: дата, время и текст (можно выделить и
/// скопировать). С [actions] — меню действий, как в «Архиве».
class NoteViewPage extends StatelessWidget {
  const NoteViewPage({super.key, required this.note, this.actions});

  final Note note;
  final NoteActions? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(formatDateTime(note.createdAt)),
        actions: [
          if (actions case final actions?)
            IconButton(
              key: const Key('note_view_actions'),
              tooltip: l10n.noteActionsTooltip,
              icon: const Icon(Icons.more_vert),
              onPressed: () => showNoteActions(context, note, actions),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SelectableText(
          note.text,
          key: const Key('note_view_text'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
