// lib/features/notes/data/notes_session_store.dart
//
// Мелкое состояние экрана записей, которое переживает перезапуск:
// черновик в поле ввода, незаконченная правка записи, позиции прокрутки.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Незаконченная правка: какая запись (по времени) и введённый текст.
class EditingDraft {
  const EditingDraft(this.noteCreatedAt, this.text);

  final String noteCreatedAt;
  final String text;
}

class NotesSessionStore {
  static const String draftTextKey = 'draft_text';
  static const String editingNoteStateKey = 'editing_note_state';
  static const String notesScrollKey = 'notes_scroll_position';
  static const String calendarScrollKey = 'calendar_scroll_position';

  Future<String?> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(draftTextKey);
  }

  Future<void> saveDraft(String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(draftTextKey, text);
  }

  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(draftTextKey);
  }

  Future<void> saveEditing(String noteCreatedAt, String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      editingNoteStateKey,
      jsonEncode({'noteCreatedAt': noteCreatedAt, 'text': text}),
    );
  }

  Future<void> clearEditing() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(editingNoteStateKey);
  }

  /// Сохранённая правка или null. Пустую или повреждённую — удаляет.
  Future<EditingDraft?> loadEditing() async {
    final prefs = await SharedPreferences.getInstance();
    final stateJson = prefs.getString(editingNoteStateKey);
    if (stateJson == null) return null;
    try {
      final state = jsonDecode(stateJson) as Map<String, dynamic>;
      final noteCreatedAt = state['noteCreatedAt'] as String;
      final text = state['text'] as String?;
      if (text == null || text.isEmpty) {
        await clearEditing();
        return null;
      }
      return EditingDraft(noteCreatedAt, text);
    } catch (_) {
      await clearEditing();
      return null;
    }
  }

  Future<double?> loadScroll(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key);
  }

  Future<void> saveScroll(String key, double offset) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, offset);
  }
}
