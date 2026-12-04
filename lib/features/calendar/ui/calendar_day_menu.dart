// lib/features/calendar/ui/calendar_day_menu.dart
//
// Меню долгого нажатия на записи дня в календаре:
// правка и удаление (если запись одна), копирование всего дня.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_notes.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_strings.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

/// Показывает нижнее меню для записей дня.
void showCalendarDayMenu(
  BuildContext context,
  List<Note> notes, {
  void Function(Note)? onEdit,
  void Function(Note)? onDelete,
}) {
  if (notes.isEmpty) return;
  String t(BuildContext c, String en, String ru, String uk, String de) =>
      calendarText(c, en: en, ru: ru, uk: uk, de: de);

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
                  t(context, 'Edit', 'Редактировать', 'Редагувати', 'Bearbeiten')),
              onTap: () {
                Navigator.pop(context);
                onEdit?.call(notes[0]);
              },
            ),
          ListTile(
            leading: const Icon(Icons.copy),
            title: Text(t(context, 'Copy', 'Копировать', 'Копіювати', 'Kopieren')),
            onTap: () {
              Navigator.pop(context);
              Clipboard.setData(ClipboardData(text: notesTextForDay(notes)));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t(
                    context,
                    'Copied to clipboard',
                    'Скопировано в буфер обмена',
                    'Скопійовано в буфер обміну',
                    'In Zwischenablage kopiert',
                  )),
                ),
              );
            },
          ),
          if (notes.length == 1 && onDelete != null)
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: Text(
                t(context, 'Delete', 'Удалить', 'Видалити', 'Löschen'),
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
