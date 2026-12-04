// lib/features/settings/data/notes_statistics.dart
//
// Статистика для настроек: сколько записей и в скольких днях.

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

class NotesStatistics {
  const NotesStatistics({required this.notes, required this.days});

  final int notes;
  final int days;

  factory NotesStatistics.of(Iterable<Note> all) => NotesStatistics(
        notes: all.length,
        days: all.map((n) => dayKey(n.createdAt)).toSet().length,
      );

  static Future<NotesStatistics> load([NotesRepository? repository]) async =>
      NotesStatistics.of(
          await (repository ?? NotesRepository.instance).loadAll());
}
