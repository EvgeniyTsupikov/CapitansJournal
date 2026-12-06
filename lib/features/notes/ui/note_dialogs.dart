// lib/features/notes/ui/note_dialogs.dart
//
// Диалоги над записью: правка текста, удаление, новая дата/время,
// сведения о дне. Только интерфейс — что делать с ответом, решает экран.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/notes/ui/capitalize_new_line_formatter.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Итог диалога правки: [saved] — нажато «Сохранить», иначе «Отмена».
class EditNoteResult {
  const EditNoteResult.saved(this.text) : saved = true;
  const EditNoteResult.cancelled()
      : saved = false,
        text = '';

  final bool saved;
  final String text;
}

/// Правка текста. null — диалог закрыт касанием вне его (без кнопок).
/// [onChanged] получает текст при каждом изменении (для черновика правки).
Future<EditNoteResult?> showEditNoteDialog(
  BuildContext context, {
  required String initialText,
  required void Function(String text) onChanged,
}) {
  final l10n = AppLocalizations.of(context)!;
  final editController = TextEditingController(text: initialText);
  editController.addListener(() => onChanged(editController.text));
  return showDialog<EditNoteResult>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.editNote),
      content: TextField(
        controller: editController,
        maxLines: null,
        autofocus: true,
        inputFormatters: [CapitalizeNewLineFormatter()],
        decoration: InputDecoration(hintText: l10n.enterNoteText),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.pop(context, const EditNoteResult.cancelled()),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
              context, EditNoteResult.saved(editController.text.trim())),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
}

/// Подтверждение удаления. true — удалить.
Future<bool> confirmDeleteNote(BuildContext context, Note note) async {
  final l10n = AppLocalizations.of(context)!;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Row(
        children: [
          Icon(Icons.warning, color: Colors.red.shade700, size: 28),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.deleteNote)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.deleteConfirmation),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              note.text,
              style: const TextStyle(fontSize: 14),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.cannotUndo,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Новая дата записи с прежним временем. null — отмена.
Future<DateTime?> pickNoteDate(BuildContext context, DateTime current) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: current,
    firstDate: DateTime(2000),
    lastDate: DateTime.now().add(const Duration(days: 365)),
    helpText: AppLocalizations.of(context)!.selectDate,
  );
  if (picked == null) return null;
  return DateTime(picked.year, picked.month, picked.day, current.hour,
      current.minute, current.second, current.millisecond);
}

/// Новое время записи в тот же день. null — отмена.
Future<DateTime?> pickNoteTime(BuildContext context, DateTime current) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(current),
    helpText: AppLocalizations.of(context)!.selectTime,
  );
  if (picked == null) return null;
  return DateTime(current.year, current.month, current.day, picked.hour,
      picked.minute, current.second, current.millisecond);
}

/// Сведения о дне: сколько записей и «Итог дня» своими словами (то же
/// окно — для итогов недели, месяца и года: [fieldLabel], [fieldHint]).
/// Возвращает новый итог, если нажали «Сохранить» (пустой — стереть),
/// иначе null.
Future<String?> showDayInfoDialog(
  BuildContext context, {
  required String title,
  required int notesCount,
  String? summary,
  String? fieldLabel,
  String? fieldHint,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController(text: summary ?? '');
  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.notesCount}: $notesCount'),
            const SizedBox(height: 16),
            TextField(
              key: const Key('day_summary_field'),
              controller: controller,
              minLines: 3,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: fieldLabel ?? l10n.daySummary,
                hintText: fieldHint ?? l10n.daySummaryHint,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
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
        FilledButton(
          key: const Key('day_summary_save'),
          onPressed: () => Navigator.pop(dialogContext, controller.text),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
  return result;
}
