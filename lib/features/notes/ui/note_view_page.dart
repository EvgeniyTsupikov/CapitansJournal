// lib/features/notes/ui/note_view_page.dart
//
// Одна запись целиком: дата, время и текст (можно выделить и
// скопировать). Открывается из поиска и из приёмов БАДа. С действиями —
// меню, как в «Архиве» (правка, дата, время, удаление); с [notes] экран
// обновляется после правки, а удалённая запись так и отмечается.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/notes/ui/day_section.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class NoteViewPage extends StatelessWidget {
  const NoteViewPage({
    super.key,
    required this.note,
    this.actions,
    this.notes,
    this.highlight = const [],
  });

  final Note note;
  final NoteActions? actions;

  /// Записи — чтобы обновлять экран после правки и удаления.
  final NotesController? notes;

  /// Найденные места в тексте (начало, конец) — подсвечиваются.
  final List<(int, int)> highlight;

  @override
  Widget build(BuildContext context) {
    final notes = this.notes;
    if (notes == null) return _build(context, removed: false);
    return ListenableBuilder(
      listenable: notes,
      builder: (context, _) =>
          _build(context, removed: !notes.notes.contains(note)),
    );
  }

  Widget _build(BuildContext context, {required bool removed}) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyLarge;
    final text = note.text;
    // Подсветка — только пока текст тот же (после правки места другие).
    final marks = [
      for (final (start, end) in highlight)
        if (end <= text.length) (start, end),
    ];
    final spans = <TextSpan>[];
    var at = 0;
    for (final (start, end) in marks) {
      if (start < at) continue;
      spans.add(TextSpan(text: text.substring(at, start)));
      spans.add(
        TextSpan(
          text: text.substring(start, end),
          style: TextStyle(
            backgroundColor: theme.colorScheme.primaryContainer,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      );
      at = end;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return Scaffold(
      appBar: AppBar(
        title: Text(formatDateTime(note.createdAt)),
        actions: [
          if (actions case final actions? when !removed)
            IconButton(
              key: const Key('note_view_actions'),
              tooltip: l10n.noteActionsTooltip,
              icon: const Icon(Icons.more_vert),
              onPressed: () => showNoteActions(context, note, actions),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (removed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                l10n.noteViewRemoved,
                key: const Key('note_view_removed'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          SelectableText.rich(
            TextSpan(style: style, children: spans),
            key: const Key('note_view_text'),
          ),
        ],
      ),
    );
  }
}
