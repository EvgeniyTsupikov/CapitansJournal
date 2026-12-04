// lib/features/calendar/ui/calendar_day_row.dart
//
// Строки таблицы календаря: заголовок колонок и строка одного дня
// (число и стрелка, локация, записи с кнопками «Показать все»/«Свернуть»).
// Состояние «развёрнут ли день» хранит экран, строка только сообщает о нажатиях.

import 'package:flutter/material.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/calendar/ui/calendar_strings.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

/// Минимальная высота ячейки.
const double _minRowHeight = 55.0;

/// Доли ширины экрана для колонок «Дата» и «Локация».
const double _dateColumnShare = 0.15;
const double _locationColumnShare = 0.2;

TextStyle _hintStyle() => TextStyle(
      fontSize: 12,
      color: Colors.grey.shade600,
      fontStyle: FontStyle.italic,
    );

/// Заголовок таблицы: «Дата», «Локация», «КЖ лог».
class CalendarTableHeader extends StatelessWidget {
  const CalendarTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    const bold = TextStyle(fontWeight: FontWeight.bold);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.3),
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: width * _dateColumnShare,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(isEnglish ? 'Date' : 'Дата', style: bold),
            ),
          ),
          SizedBox(
            width: width * _locationColumnShare,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                calendarText(context,
                    en: 'Location', ru: 'Локация', uk: 'Локація', de: 'Ort'),
                style: bold,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                calendarText(context,
                    en: 'Daily Log',
                    ru: 'КЖ лог',
                    uk: 'Щоденний лог',
                    de: 'Tageslog'),
                style: bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Строка одного дня месяца.
class CalendarDayRow extends StatelessWidget {
  /// Число месяца (1–31).
  final int day;

  /// Записи дня, отсортированные по времени.
  final List<Note> notes;

  /// Значение #location за день или null.
  final String? location;

  final bool isExpanded;

  /// Стрелка у даты.
  final VoidCallback onToggle;

  /// «Показать все».
  final VoidCallback onShowAll;

  /// «Свернуть».
  final VoidCallback onCollapse;

  /// Нажатие на ячейку локации.
  final VoidCallback onLocationTap;

  /// Долгое нажатие на записи дня.
  final VoidCallback onLongPress;

  const CalendarDayRow({
    super.key,
    required this.day,
    required this.notes,
    required this.location,
    required this.isExpanded,
    required this.onToggle,
    required this.onShowAll,
    required this.onCollapse,
    required this.onLocationTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: width * _dateColumnShare, child: _dateCell(context)),
          SizedBox(
            width: width * _locationColumnShare,
            child: _locationCell(context),
          ),
          Expanded(child: _notesCell(context)),
        ],
      ),
    );
  }

  Widget _cell({required Widget child}) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minRowHeight),
        child: Padding(padding: const EdgeInsets.all(12), child: child),
      );

  Widget _dateCell(BuildContext context) {
    return _cell(
      child: Row(
        children: [
          Expanded(
            child: Text(
              day.toString().padLeft(2, '0'),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          if (notes.isNotEmpty)
            GestureDetector(
              onTap: onToggle,
              child: Icon(
                isExpanded ? Icons.expand_less : Icons.expand_more,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _locationCell(BuildContext context) {
    return _cell(
      child: GestureDetector(
        onTap: onLocationTap,
        child: location != null
            ? Text(location!, style: const TextStyle(fontSize: 12))
            : Text(
                calendarText(context,
                    en: 'No location',
                    ru: 'Нет локации',
                    uk: 'Немає локації',
                    de: 'Kein Ort'),
                style: _hintStyle(),
              ),
      ),
    );
  }

  Widget _notesCell(BuildContext context) {
    final hasNotes = notes.isNotEmpty;
    return _cell(
      child: GestureDetector(
        onLongPress: hasNotes ? onLongPress : null,
        child: hasNotes
            ? _notesColumn(context)
            : Text(
                calendarText(context,
                    en: 'No notes',
                    ru: 'Нет записей',
                    uk: 'Немає записів',
                    de: 'Keine Notizen'),
                style: _hintStyle(),
              ),
      ),
    );
  }

  Widget _notesColumn(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isExpanded)
          for (var i = 0; i < notes.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i < notes.length - 1 ? 8 : 0),
              child: Text(
                '${formatTime(notes[i].createdAt)}: ${notes[i].text}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
        if (isExpanded)
          _linkButton(
            context,
            icon: Icons.expand_less,
            label: calendarText(context,
                en: 'Collapse', ru: 'Свернуть', uk: 'Згорнути', de: 'Einklappen'),
            onTap: onCollapse,
          )
        else
          _linkButton(
            context,
            icon: Icons.expand_more,
            label: calendarText(context,
                en: 'Show all',
                ru: 'Показать все',
                uk: 'Показати все',
                de: 'Alle anzeigen'),
            onTap: onShowAll,
          ),
      ],
    );
  }

  Widget _linkButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final color = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }
}
