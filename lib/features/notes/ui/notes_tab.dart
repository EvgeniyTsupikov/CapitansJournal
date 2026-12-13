// lib/features/notes/ui/notes_tab.dart
//
// Вкладка «Заметки»: поле ввода сверху и записи по дням (новые сверху).
// Сегодняшний день раскрыт по умолчанию.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/notes/ui/day_section.dart';
import 'package:flutter_test_logger/features/notes/ui/note_input.dart';

class NotesTab extends StatelessWidget {
  const NotesTab({
    super.key,
    required this.notesByDay,
    required this.inputController,
    required this.inputFocus,
    required this.scrollController,
    required this.animationsEnabled,
    required this.expandedDays,
    required this.onToggleDay,
    required this.onSend,
    required this.onCopyDay,
    required this.onDayInfo,
    required this.actions,
    this.hasSummary,
    this.onSupplements,
  });

  /// Записи по дням (`ГГГГ-ММ-ДД`), внутри дня новые сверху.
  final Map<String, List<Note>> notesByDay;
  final TextEditingController inputController;
  final FocusNode inputFocus;
  final ScrollController scrollController;
  final bool animationsEnabled;

  /// Раскрытые/свёрнутые дни. Хранится на экране, чтобы не сбрасываться
  /// при переключении вкладок.
  final Map<String, bool> expandedDays;
  final void Function(String dayKey, bool expanded) onToggleDay;

  /// Отправить запись; [at] — выбранные дата и время или null («сейчас»).
  final void Function(DateTime? at) onSend;
  final void Function(String dayKey) onCopyDay;
  final void Function(String dayKey) onDayInfo;

  /// Есть ли у дня «Итог дня» (значок ⓘ закрашен).
  final bool Function(String dayKey)? hasSummary;
  final NoteActions actions;

  /// «Принял БАД» у поля ввода (null — кнопки нет).
  final VoidCallback? onSupplements;

  @override
  Widget build(BuildContext context) {
    final keys = notesByDay.keys.toList()..sort((a, b) => b.compareTo(a));
    final todayKey = dayKey(DateTime.now());
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: NoteInput(
            focusNode: inputFocus,
            controller: inputController,
            onSupplements: onSupplements,
            onSend: () => onSend(null),
            onSendWithDateTime: (dateTime) {
              if (dateTime != null) onSend(dateTime);
            },
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: scrollController,
            itemCount: keys.length,
            itemBuilder: (context, index) {
              final key = keys[index];
              final expanded = expandedDays[key] ?? (key == todayKey);
              return DaySection(
                title: formatDayKey(key),
                notes: notesByDay[key]!,
                isExpanded: expanded,
                formatTime: formatTime,
                animationsEnabled: animationsEnabled,
                onToggle: () => onToggleDay(key, !expanded),
                onCopy: () => onCopyDay(key),
                onInfo: () => onDayInfo(key),
                hasSummary: hasSummary?.call(key) ?? false,
                actions: actions,
              );
            },
          ),
        ),
      ],
    );
  }
}
