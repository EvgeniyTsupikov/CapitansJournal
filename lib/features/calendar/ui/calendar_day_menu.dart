// lib/features/calendar/ui/calendar_day_menu.dart
//
// Меню долгого нажатия на записи дня в календаре:
// правка и удаление (если запись одна), копирование всего дня.

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_notes.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Показывает нижнее меню для записей дня.
void showCalendarDayMenu(
  BuildContext context,
  List<Note> notes, {
  void Function(Note)? onEdit,
  void Function(Note)? onDelete,
}) {
  if (notes.isEmpty) return;
  final l10n = AppLocalizations.of(context)!;

  showModalBottomSheet(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (notes.length == 1)
            ListTile(
              leading: const Icon(Icons.edit),
              title: Text(
                  l10n.edit),
              onTap: () {
                Navigator.pop(context);
                onEdit?.call(notes[0]);
              },
            ),
          ListTile(
            leading: const Icon(Icons.copy),
            title: Text(l10n.copy),
            onTap: () {
              Navigator.pop(context);
              Clipboard.setData(ClipboardData(text: notesTextForDay(notes)));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.copiedToClipboard),
                ),
              );
            },
          ),
          if (notes.length == 1 && onDelete != null)
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: Text(
                l10n.delete,
                style: const TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(context);
                onDelete(notes[0]);
              },
            ),
        ],
      ),
    ),
  );
}
