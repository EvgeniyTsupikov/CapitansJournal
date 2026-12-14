// lib/features/search/data/global_search.dart
//
// Единый поиск: кроме записей — квесты (в том числе выполненные),
// рутины (название и шаги) и упражнения (название, описание, теги).
// Правила те же, что у поиска по записям: все слова запроса, регистр и
// «ё» не важны. Всё на устройстве.

import 'package:flutter_test_logger/features/exercises/models/exercise.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/features/search/data/note_search.dart';

String _norm(String s) => s.toLowerCase().replaceAll('ё', 'е');

bool _all(List<String> terms, String haystack) {
  final text = _norm(haystack);
  return terms.every(text.contains);
}

List<Routine> searchRoutines(Iterable<Routine> routines, String query) {
  final terms = searchTerms(query);
  if (terms.isEmpty) return const [];
  return [
    for (final r in routines)
      if (_all(terms, '${r.title}\n${r.steps.join('\n')}')) r,
  ];
}

List<Exercise> searchExercises(Iterable<Exercise> exercises, String query) {
  final terms = searchTerms(query);
  if (terms.isEmpty) return const [];
  return [
    for (final e in exercises)
      if (_all(terms, '${e.name}\n${e.description}\n${e.tags.join(' ')}')) e,
  ];
}
