// lib/features/notes/data/notes_controller.dart
//
// Состояние записей для экранов: список, добавление, правка, перенос
// даты/времени, корзина. Сохраняет через [NotesRepository] и пишет
// действия в журнал («История»). Без виджетов — тестируется отдельно.

import 'package:flutter/foundation.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/history/data/action_log_store.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/trash/data/trash_store.dart';
import 'package:flutter_test_logger/features/trash/models/deleted_note.dart';

class NotesController extends ChangeNotifier {
  NotesController({
    required this.history,
    required this.trash,
    NotesRepository? repository,
    this.onError,
  }) : _repoOverride = repository;

  final ActionLogStore history;
  final TrashStore trash;

  /// Вызывается, если сохранить изменение не удалось.
  void Function(Object error)? onError;

  final NotesRepository? _repoOverride;
  NotesRepository get _repo => _repoOverride ?? NotesRepository.instance;

  final List<Note> _notes = [];

  /// Записи, новые сверху. Список живой: календарь читает его напрямую.
  List<Note> get notes => _notes;

  Future<void> load() async {
    // В старом режиме (база недоступна) хранилище пишет этот список в JSON.
    _repo.legacySnapshot = () => _notes;
    try {
      final loaded = await _repo.loadAll();
      _notes
        ..clear()
        ..addAll(loaded);
      notifyListeners();
    } catch (e) {
      onError?.call(e);
    }
  }

  Map<String, List<Note>>? _grouped;

  /// Любое изменение записей сбрасывает кэш группировки по дням.
  @override
  void notifyListeners() {
    _grouped = null;
    super.notifyListeners();
  }

  /// Записи по дням (`ГГГГ-ММ-ДД`), внутри дня новые сверху. Результат
  /// кэшируется до следующего изменения записей; его нельзя менять.
  Map<String, List<Note>> groupedByDay() => _grouped ??= _group();

  Map<String, List<Note>> _group() {
    final map = <String, List<Note>>{};
    for (final n in _notes) {
      map.putIfAbsent(dayKey(n.createdAt), () => []).add(n);
    }
    for (final v in map.values) {
      v.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return map;
  }

  /// Сохраняет новую запись. false — не удалось (ошибка уже передана в [onError]).
  Future<bool> add(Note note) async {
    try {
      final saved = await _repo.add(note);
      _notes.add(saved);
      _sort();
      notifyListeners();
      history.log('create', saved.text);
      return true;
    } catch (e) {
      onError?.call(e);
      return false;
    }
  }

  /// Добавляет записи из импорта. Возвращает, сколько сохранено; при
  /// ошибке остальные записи всё равно пробуются. В «Историю» импорт не
  /// пишется по записи — его итог уходит в системный журнал.
  Future<int> importNotes(List<Note> notes) async {
    var saved = 0;
    for (final note in notes) {
      try {
        _notes.add(await _repo.add(note));
        saved++;
      } catch (e) {
        onError?.call(e);
      }
    }
    _sort();
    notifyListeners();
    return saved;
  }

  void updateText(Note note, String newText) {
    final oldText = note.text;
    note.text = newText;
    _sort();
    notifyListeners();
    _persist(() => _repo.updateText(note));
    history.log('edit', newText, metadata: {'oldText': oldText});
  }

  /// Новая дата (время остаётся прежним).
  void changeDate(Note note, DateTime newDateTime) {
    _moveTo(note, newDateTime);
    history.log(
      'change_date',
      note.text,
      metadata: {'newDate': newDateTime.toIso8601String()},
    );
  }

  /// Новое время (дата остаётся прежней).
  void changeTime(Note note, DateTime newDateTime) {
    _moveTo(note, newDateTime);
    history.log(
      'change_time',
      note.text,
      metadata: {'newTime': newDateTime.toIso8601String()},
    );
  }

  void moveToTrash(Note note) {
    _notes.remove(note);
    trash.add(note);
    notifyListeners();
    _persist(() => _repo.remove(note));
    history.log('delete', note.text);
  }

  Future<void> restore(DeletedNote deleted) async {
    try {
      final restored = await _repo.restore(deleted.note);
      trash.remove(deleted);
      _notes.add(restored);
      _sort();
      notifyListeners();
      history.log('restore', restored.text);
    } catch (e) {
      onError?.call(e);
    }
  }

  void _moveTo(Note note, DateTime newDateTime) {
    note.createdAt = newDateTime;
    _sort();
    notifyListeners();
    _persist(() => _repo.updateDateTime(note));
  }

  void _sort() => _notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Future<void> _persist(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      onError?.call(e);
    }
  }
}
