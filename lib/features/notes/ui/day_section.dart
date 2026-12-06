// lib/features/notes/ui/day_section.dart
//
// День на вкладке «Заметки»: заголовок (дата, ⓘ, копировать, свернуть)
// и записи дня. Долгое нажатие на запись открывает меню действий.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

const double _headerHeight = 56;

/// Действия над записью из меню долгого нажатия.
class NoteActions {
  const NoteActions({
    required this.onEdit,
    required this.onCopy,
    required this.onChangeDate,
    required this.onChangeTime,
    required this.onDelete,
  });

  final void Function(Note note) onEdit;
  final void Function(Note note) onCopy;
  final void Function(Note note) onChangeDate;
  final void Function(Note note) onChangeTime;
  final void Function(Note note) onDelete;
}

class DaySection extends StatelessWidget {
  const DaySection({
    super.key,
    required this.title,
    required this.notes,
    required this.isExpanded,
    required this.formatTime,
    required this.animationsEnabled,
    required this.onToggle,
    required this.onCopy,
    required this.onInfo,
    required this.actions,
    this.hasSummary = false,
  });

  /// Дата дня для заголовка (ДД.ММ.ГГГГ).
  final String title;
  final List<Note> notes;
  final bool isExpanded;
  final String Function(DateTime) formatTime;
  final bool animationsEnabled;
  final VoidCallback onToggle;
  final VoidCallback onCopy;
  final VoidCallback onInfo;

  /// У дня есть «Итог дня» — значок ⓘ закрашен.
  final bool hasSummary;
  final NoteActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final body = isExpanded
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final note in notes)
                _NoteTile(note: note, formatTime: formatTime, actions: actions),
            ],
          )
        : const SizedBox.shrink();

    return Column(
      children: [
        // Заголовок дня
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          height: _headerHeight,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggle,
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              IconButton(
                key: Key('day_info_$title'),
                icon: Icon(
                  hasSummary ? Icons.info : Icons.info_outline,
                  size: 18,
                ),
                onPressed: onInfo,
                tooltip: l10n.dayInfo,
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 18),
                onPressed: onCopy,
                tooltip: l10n.copy,
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onToggle,
                child: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
              ),
            ],
          ),
        ),
        // Записи дня — с анимацией раскрытия или без
        animationsEnabled
            ? AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: body,
              )
            : body,
      ],
    );
  }
}

/// Меню действий с записью (долгое нажатие): правка, копирование,
/// смена даты и времени, удаление. Им пользуются «Заметки» и «Архив».
void showNoteActions(BuildContext context, Note note, NoteActions actions) {
  final l10n = AppLocalizations.of(context)!;
  void run(BuildContext sheetContext, void Function(Note) action) {
    Navigator.pop(sheetContext);
    action(note);
  }

  showModalBottomSheet(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: Text(l10n.editText),
            onTap: () => run(context, actions.onEdit),
          ),
          ListTile(
            leading: const Icon(Icons.copy),
            title: Text(l10n.copy),
            onTap: () => run(context, actions.onCopy),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(l10n.changeDate),
            onTap: () => run(context, actions.onChangeDate),
          ),
          ListTile(
            leading: const Icon(Icons.access_time),
            title: Text(l10n.changeTime),
            onTap: () => run(context, actions.onChangeTime),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
            onTap: () => run(context, actions.onDelete),
          ),
        ],
      ),
    ),
  );
}

/// Одна запись: время и текст; долгое нажатие — меню действий.
class _NoteTile extends StatelessWidget {
  const _NoteTile({
    required this.note,
    required this.formatTime,
    required this.actions,
  });

  final Note note;
  final String Function(DateTime) formatTime;
  final NoteActions actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onLongPress: () => showNoteActions(context, note, actions),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatTime(note.createdAt),
                style: TextStyle(fontSize: 12, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 4),
              Text(note.text, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }
}
