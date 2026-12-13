// lib/features/supplements/ui/supplement_details.dart
//
// Окно вещества (нажатие в Архив → «БАДы»): название, категория, другие
// названия, доза по умолчанию, сколько раз принималось, первый и
// последний приём, сколько всего (по единицам). Нажатие на число приёмов —
// список приёмов с датами (новые сверху), нажатие на приём — сама запись.
// «Настройки» в окне — правка вещества (то же, что долгое нажатие).
// Долгое нажатие на приём — «не приём» («кончился магний»): упоминание
// остаётся в списке серым и не считается.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/notes/ui/day_section.dart';
import 'package:flutter_test_logger/features/notes/ui/note_view_page.dart';
import 'package:flutter_test_logger/features/stats/data/day_stats.dart';
import 'package:flutter_test_logger/features/stats/ui/day_stats_view.dart';
import 'package:flutter_test_logger/features/supplements/data/intake_matcher.dart';
import 'package:flutter_test_logger/features/supplements/data/supplements_store.dart';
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

/// Отмечено ли упоминание «не приём» — по справочнику сейчас.
bool _isNotIntake(SupplementsStore store, Intake intake) =>
    store.byId(intake.supplement.id)?.notIntakes.contains(intake.noteKey) ??
    intake.notIntake;

/// Окно вещества; true — нажали «Настройки». [intakes] — все упоминания
/// (новые сверху), отметки «не приём» берутся из [store].
Future<bool> showSupplementDetails(
  BuildContext context, {
  required SupplementsStore store,
  required Supplement supplement,
  required String? categoryName,
  required List<Intake> intakes,
  NoteActions? actions,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final grey = TextStyle(color: Colors.grey.shade600);
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => ListenableBuilder(
      listenable: store,
      builder: (dialogContext, _) {
        final counted = [
          for (final i in intakes)
            if (!_isNotIntake(store, i)) i,
        ];
        final totals = intakeTotals(counted);
        return AlertDialog(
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
                      l10n.supplementIntakes(counted.length),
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
                          store: store,
                          supplement: supplement,
                          intakes: intakes,
                          actions: actions,
                        ),
                      ),
                    ),
                  ),
                  if (counted.isNotEmpty) ...[
                    Text(
                      l10n.supplementFirstIntake(
                        formatDateTime(counted.last.at),
                      ),
                    ),
                    Text(
                      l10n.supplementLastIntake(
                        formatDateTime(counted.first.at),
                      ),
                    ),
                  ],
                  if (totals.isNotEmpty) Text(l10n.supplementTotal(totals)),
                  if (counted.isNotEmpty) ...[
                    const Divider(height: 24),
                    DayStatsView(
                      stats: computeDayStats(
                        active: {for (final i in counted) dayKey(i.at)},
                        today: DateTime.now(),
                      ),
                    ),
                  ],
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
        );
      },
    ),
  );
  return result ?? false;
}

/// Упоминания вещества: дата и время, доза; нажатие — запись, долгое
/// нажатие — «не приём» / «приём».
class SupplementIntakesPage extends StatelessWidget {
  const SupplementIntakesPage({
    super.key,
    required this.store,
    required this.supplement,
    required this.intakes,
    this.actions,
  });

  final SupplementsStore store;
  final Supplement supplement;

  /// Новые сверху, вместе с «не приём».
  final List<Intake> intakes;
  final NoteActions? actions;

  Future<void> _toggle(BuildContext context, Intake intake) async {
    final l10n = AppLocalizations.of(context)!;
    final notIntake = _isNotIntake(store, intake);
    final ok = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListTile(
          key: const Key('intake_toggle'),
          leading: Icon(notIntake ? Icons.check_circle_outline : Icons.block),
          title: Text(
            notIntake ? l10n.supplementIsIntake : l10n.supplementNotIntake,
          ),
          onTap: () => Navigator.pop(sheetContext, true),
        ),
      ),
    );
    if (ok != true) return;
    await store.setNotIntake(supplement, intake.noteKey, notIntake: !notIntake);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final counted = intakes.where((i) => !_isNotIntake(store, i)).length;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${supplement.name} · ${l10n.supplementIntakes(counted)}',
            ),
          ),
          body: ListView.builder(
            itemCount: intakes.length + 1,
            itemBuilder: (context, index) {
              if (index == intakes.length) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.supplementIntakesHint,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                );
              }
              final intake = intakes[index];
              final notIntake = _isNotIntake(store, intake);
              final dose = intake.fromDefault
                  ? '${intakeDose(intake)} · ${l10n.supplementFromDefault}'
                  : intakeDose(intake);
              final faded = notIntake
                  ? TextStyle(
                      color: Colors.grey.shade500,
                      decoration: TextDecoration.lineThrough,
                    )
                  : null;
              return ListTile(
                key: Key('intake_$index'),
                leading: Icon(
                  notIntake ? Icons.block : Icons.medication_outlined,
                  color: notIntake ? Colors.grey.shade500 : null,
                ),
                title: Text(formatDateTime(intake.at), style: faded),
                subtitle: Text(
                  notIntake ? l10n.supplementExcluded : dose,
                  style: notIntake
                      ? TextStyle(color: Colors.grey.shade500)
                      : null,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        NoteViewPage(note: intake.note, actions: actions),
                  ),
                ),
                onLongPress: () => _toggle(context, intake),
              );
            },
          ),
        );
      },
    );
  }
}
