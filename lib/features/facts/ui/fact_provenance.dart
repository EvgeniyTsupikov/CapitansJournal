// lib/features/facts/ui/fact_provenance.dart
//
// Происхождение локации дня мелким текстом под ней:
//   Предположено правилами v1 · 05.12.2026 14:10
//   Уверенность: 90%
//   По записям: [08:00 «из Мюнхена»] [11:00 «в Хоф»]
//   ✓ Подтверждено вами 05.12.2026 14:20
// Нажатие на запись показывает её текст.

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class FactProvenance extends StatelessWidget {
  const FactProvenance({super.key, required this.location, required this.notes});

  final DayLocation location;

  /// Все записи — чтобы найти записи-основания по id.
  final List<Note> notes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = TextStyle(fontSize: 12, color: Colors.grey.shade600);
    final fact = location.fact;
    String when(DateTime t) =>
        DateFormat.yMd(l10n.localeName).add_Hm().format(t.toLocal());

    final lines = <Widget>[];
    final chips = <Widget>[];
    if (fact == null) {
      lines.add(Text(l10n.factByUserInNote, style: style));
      if (location.note != null) chips.add(_noteChip(context, location.note!, null));
    } else {
      final source = switch (fact.source) {
        FactSource.user => l10n.factByUser,
        FactSource.rules => l10n.factByRules(fact.sourceDetail ?? ''),
        FactSource.ai => l10n.factByAi(fact.sourceDetail ?? ''),
      };
      lines.add(Text('$source · ${when(fact.createdAt)}', style: style));
      if (fact.confidence != null) {
        lines.add(Text(
          l10n.factConfidence((fact.confidence! * 100).round()),
          style: style,
        ));
      }
      for (final e in fact.evidence) {
        final note = notes.where((n) => n.id == e.noteId).firstOrNull;
        chips.add(note == null
            ? Chip(
                label: Text(l10n.factNoteDeleted, style: style),
                visualDensity: VisualDensity.compact,
              )
            : _noteChip(context, note, e.quote));
      }
      if (fact.source != FactSource.user && fact.decidedAt != null) {
        final decided = fact.status == FactStatus.edited
            ? l10n.factEdited(when(fact.decidedAt!))
            : l10n.factConfirmed(when(fact.decidedAt!));
        lines.add(Text(decided, style: style));
      }
    }

    return Column(
      key: const ValueKey('fact_provenance'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...lines.take(fact?.confidence != null ? 2 : 1),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(l10n.factEvidence, style: style),
          Wrap(spacing: 4, runSpacing: -8, children: chips),
        ],
        ...lines.skip(fact?.confidence != null ? 2 : 1),
      ],
    );
  }

  Widget _noteChip(BuildContext context, Note note, String? quote) {
    final label = quote == null
        ? formatTime(note.createdAt)
        : '${formatTime(note.createdAt)} «$quote»';
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      visualDensity: VisualDensity.compact,
      onPressed: () => showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            DateFormat.yMMMMd(AppLocalizations.of(context)!.localeName)
                .add_Hm()
                .format(note.createdAt),
          ),
          content: SingleChildScrollView(child: Text(note.text)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppLocalizations.of(context)!.close),
            ),
          ],
        ),
      ),
    );
  }
}
