// lib/features/facts/data/facts_store.dart
//
// Факты о днях: загрузка, добавление, текущая локация дня.
//
// Хранятся в таблице `day_facts` базы. Если база недоступна (запасной
// режим), — JSON-списком в SharedPreferences, как остальные данные.
//
// Локация дня — последний принятый факт-локация. Если его нет, а в
// записях дня есть `#location: …`, написанный вами, — локация берётся
// оттуда (как «указано вами в записи»). Такой текст в базу не копируется,
// чтобы не было двух версий одного и того же.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:flutter_test_logger/core/debug/debug_log.dart';
import 'package:flutter_test_logger/core/storage/records_database.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_notes.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

/// Локация дня и откуда она взялась.
class DayLocation {
  const DayLocation(this.text, {this.fact, this.note});

  final String text;

  /// Факт, если локация из базы фактов.
  final DayFact? fact;

  /// Запись с `#location:`, если локация написана в тексте.
  final Note? note;
}

class FactsStore extends ChangeNotifier {
  FactsStore({DateTime Function()? clock, Uuid? uuid})
      : _clock = clock ?? DateTime.now,
        _uuid = uuid ?? const Uuid();

  static const String legacyKey = 'day_facts_json';

  final DateTime Function() _clock;
  final Uuid _uuid;
  final List<DayFact> _facts = [];

  /// Все факты, от старых к новым.
  List<DayFact> get facts => List.unmodifiable(_facts);

  Future<void> load() async {
    final rows = <Map<String, Object?>>[];
    try {
      final db = await RecordsDatabase.provider?.call();
      if (db != null) {
        rows.addAll(await db.readDayFacts());
      } else {
        final prefs = await SharedPreferences.getInstance();
        final json = prefs.getString(legacyKey);
        if (json != null) {
          rows.addAll([
            for (final item in jsonDecode(json) as List)
              Map<String, Object?>.from(item as Map),
          ]);
        }
      }
    } catch (error, stack) {
      DebugLog.instance.error('Факты: не удалось загрузить', error, stack);
    }
    _facts
      ..clear()
      ..addAll([
        for (final row in rows)
          if (_parse(row) case final fact?) fact,
      ]);
    notifyListeners();
  }

  static DayFact? _parse(Map<String, Object?> row) {
    try {
      return DayFact.fromJson(row);
    } catch (error, stack) {
      DebugLog.instance.error('Факты: пропущена повреждённая строка', error, stack);
      return null;
    }
  }

  /// Добавляет факт и сохраняет его.
  Future<void> add(DayFact fact) async {
    _facts.add(fact);
    notifyListeners();
    try {
      final db = await RecordsDatabase.provider?.call();
      if (db != null) {
        await db.insertDayFact(fact.toJson());
      } else {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          legacyKey,
          jsonEncode([for (final f in _facts) f.toJson()]),
        );
      }
    } catch (error, stack) {
      DebugLog.instance.error('Факты: не удалось сохранить', error, stack);
    }
  }

  /// Факты дня указанного вида, от старых к новым.
  List<DayFact> forDay(String day, String kind) =>
      [for (final f in _facts) if (f.day == day && f.kind == kind) f];

  /// Последний принятый факт-локация дня.
  DayFact? acceptedLocation(String day) {
    DayFact? latest;
    for (final fact in forDay(day, FactKind.location)) {
      if (!fact.isAccepted) continue;
      if (latest == null || !_decidedAt(fact).isBefore(_decidedAt(latest))) {
        latest = fact;
      }
    }
    return latest;
  }

  static DateTime _decidedAt(DayFact f) => f.decidedAt ?? f.createdAt;

  /// Локация дня: принятый факт, иначе `#location:` из текста записей.
  DayLocation? locationFor(String day, List<Note> dayNotes) {
    final fact = acceptedLocation(day);
    if (fact != null) {
      return DayLocation(FactLocation.fromJson(fact.value).text, fact: fact);
    }
    for (final note in dayNotes) {
      final text = extractCommandValue([note], 'location');
      if (text != null && text.isNotEmpty) return DayLocation(text, note: note);
    }
    return null;
  }

  /// Итог дня (последний ваш); null — не написан или стёрт.
  String? daySummary(String day) => summaryOf(FactKind.summary, day);

  /// Записать итог дня (пустой — стереть).
  Future<void> setDaySummary(String day, String text) =>
      setSummary(FactKind.summary, day, text);

  /// Итог вида [kind] (день, неделя, месяц, год) для периода, который
  /// начинается в [day]; null — не написан или стёрт.
  String? summaryOf(String kind, String day) {
    DayFact? latest;
    for (final fact in forDay(day, kind)) {
      if (!fact.isAccepted) continue;
      if (latest == null || !_decidedAt(fact).isBefore(_decidedAt(latest))) {
        latest = fact;
      }
    }
    final text = (latest?.value['text'] as String?)?.trim() ?? '';
    return text.isEmpty ? null : text;
  }

  /// Все написанные итоги вида [kind]: первый день периода → текст.
  Map<String, String> summaries(String kind) => {
        for (final day in {
          for (final f in _facts)
            if (f.kind == kind) f.day,
        })
          if (summaryOf(kind, day) case final text?) day: text,
      };

  /// Записать итог (пустой — стереть). Прежний остаётся в истории
  /// фактов: новый ссылается на него.
  Future<void> setSummary(String kind, String day, String text) {
    final now = _clock().toUtc();
    DayFact? previous;
    for (final fact in forDay(day, kind)) {
      if (fact.isAccepted) previous = fact;
    }
    return add(DayFact(
      id: _uuid.v7(),
      day: day,
      kind: kind,
      value: {'text': text.trim()},
      source: FactSource.user,
      status: FactStatus.confirmed,
      createdAt: now,
      decidedAt: now,
      supersedes: previous?.id,
    ));
  }

  /// Локация, заданная вами (из календаря).
  Future<void> setUserLocation(String day, String text) {
    final now = _clock().toUtc();
    return add(DayFact(
      id: _uuid.v7(),
      day: day,
      kind: FactKind.location,
      value: FactLocation(text).toJson(),
      source: FactSource.user,
      status: FactStatus.confirmed,
      createdAt: now,
      decidedAt: now,
      supersedes: acceptedLocation(day)?.id,
    ));
  }

  /// Решение по предположению правил или ИИ: принять ([edited] — с
  /// правкой текста) или отклонить. Сохраняется как факт с исходным
  /// источником, уверенностью и основаниями.
  Future<void> decide({
    required String day,
    required FactLocation suggested,
    required FactSource source,
    required String sourceDetail,
    required double? confidence,
    required List<FactEvidence> evidence,
    required FactStatus status,
    String? editedText,
  }) {
    final now = _clock().toUtc();
    final value = editedText == null
        ? suggested
        : FactLocation(editedText, suggested.places);
    return add(DayFact(
      id: _uuid.v7(),
      day: day,
      kind: FactKind.location,
      value: value.toJson(),
      source: source,
      sourceDetail: sourceDetail,
      confidence: confidence,
      evidence: evidence,
      status: status,
      createdAt: now,
      decidedAt: now,
      supersedes:
          status == FactStatus.rejected ? null : acceptedLocation(day)?.id,
    ));
  }
}
