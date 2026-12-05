// lib/features/calendar/ui/calendar_day_dialog.dart
//
// Окно с записями одного дня (по нажатию на день в сетке месяца):
// дата, локация (с происхождением) и записи по времени. Нажатие на локацию — её выбор,
// долгое нажатие на записи — меню дня (правка, копирование, удаление).

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

Future<void> showCalendarDayDialog(
  BuildContext context, {
  required DateTime date,
  required List<Note> notes,
  required String? location,
  Widget? provenance,
  required VoidCallback onLocationTap,
  required VoidCallback onNotesLongPress,
}) {
  final l10n = AppLocalizations.of(context)!;
  final hint = TextStyle(
    color: Colors.grey.shade600,
    fontStyle: FontStyle.italic,
  );

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(DateFormat.yMMMMd(l10n.localeName).format(date)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                Navigator.pop(dialogContext);
                onLocationTap();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: location != null
                          ? Text(location)
                          : Text(l10n.calendarNoLocation, style: hint),
                    ),
                  ],
                ),
              ),
            ),
            if (provenance != null)
              Padding(
                padding: const EdgeInsets.only(left: 26),
                child: provenance,
              ),
            const Divider(),
            if (notes.isEmpty)
              Text(l10n.calendarNoNotes, style: hint)
            else
              GestureDetector(
                onLongPress: () {
                  Navigator.pop(dialogContext);
                  onNotesLongPress();
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final note in notes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '${formatTime(note.createdAt)}: ${note.text}',
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.close),
        ),
      ],
    ),
  );
}
