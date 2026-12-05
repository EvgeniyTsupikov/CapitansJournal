// lib/features/calendar/ui/calendar_day_row.dart
//
// Строки таблицы календаря: заголовок колонок и строка одного дня
// (число и стрелка, локация, записи с кнопками «Показать все»/«Свернуть»).
// Состояние «развёрнут ли день» хранит экран, строка только сообщает о нажатиях.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Минимальная высота ячейки.
const double _minRowHeight = 55.0;

/// Ширина колонки «Дата»: двузначное число и стрелка в одну строку.
const double _dateColumnWidth = 64.0;

/// Доля ширины экрана для колонки «Локация».
const double _locationColumnShare = 0.2;

/// Заголовок колонки в одну строку: длинное слово уменьшается,
/// а не переносится по буквам («Locatio / n»).
Widget _headerText(String text, TextStyle style) => FittedBox(
  fit: BoxFit.scaleDown,
  alignment: Alignment.centerLeft,
  child: Text(text, style: style, maxLines: 1, softWrap: false),
);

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
    final l10n = AppLocalizations.of(context)!;
    const bold = TextStyle(fontWeight: FontWeight.bold);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _dateColumnWidth,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
              child: _headerText(l10n.calendarDate, bold),
            ),
          ),
          SizedBox(
            width: width * _locationColumnShare,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _headerText(l10n.calendarLocation, bold),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(l10n.calendarDailyLog, style: bold),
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
          SizedBox(width: _dateColumnWidth, child: _dateCell(context)),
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
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _minRowHeight),
      child: Padding(
        // Справа меньше отступ, чтобы число и стрелка уместились в строку.
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        child: _dateContent(context),
      ),
    );
  }

  Widget _dateContent(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            day.toString().padLeft(2, '0'),
            style: const TextStyle(fontWeight: FontWeight.w500),
            maxLines: 1,
            softWrap: false,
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
    );
  }

  Widget _locationCell(BuildContext context) {
    return _cell(
      child: GestureDetector(
        onTap: onLocationTap,
        child: location != null
            ? Text(location!, style: const TextStyle(fontSize: 12))
            : Text(
                AppLocalizations.of(context)!.calendarNoLocation,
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
                AppLocalizations.of(context)!.calendarNoNotes,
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
            label: AppLocalizations.of(context)!.collapse,
            onTap: onCollapse,
          )
        else
          _linkButton(
            context,
            icon: Icons.expand_more,
            label: AppLocalizations.of(context)!.showAll,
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
