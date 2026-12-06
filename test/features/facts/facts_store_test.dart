// test/features/facts/facts_store_test.dart
//
// Факты о днях: сохранение в базе и без неё, локация дня (факт важнее
// `#location:` из текста), история решений через supersedes.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/records_database.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';

import '../../helpers/in_memory_notes.dart';

void main() {
  var now = DateTime.utc(2026, 12, 5, 13);
  FactsStore store() => FactsStore(clock: () => now);

  Future<void> decideMunich(FactsStore facts, FactStatus status,
      {String? edited}) {
    return facts.decide(
      day: '2026-12-05',
      suggested: const FactLocation('Мюнхен, Германия', [
        LocationPlace(2867714, 'Мюнхен', 'DE'),
      ]),
      source: FactSource.rules,
      sourceDetail: 'v1',
      confidence: 0.9,
      evidence: const [FactEvidence('note-1', 'из Мюнхена')],
      status: status,
      editedText: edited,
    );
  }

  group('с базой', () {
    useInMemoryNotes();
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('итог дня: последний, переживает перезагрузку, стирается', () async {
      final facts = store();
      expect(facts.daySummary('2026-12-05'), isNull);
      await facts.setDaySummary('2026-12-05', ' Первый ');
      now = now.add(const Duration(minutes: 1));
      await facts.setDaySummary('2026-12-05', 'Второй');
      expect(facts.daySummary('2026-12-05'), 'Второй');

      final loaded = store();
      await loaded.load();
      expect(loaded.daySummary('2026-12-05'), 'Второй');
      final history = loaded.forDay('2026-12-05', FactKind.summary);
      expect(history, hasLength(2));
      expect(history.last.supersedes, history.first.id);

      now = now.add(const Duration(minutes: 1));
      await loaded.setDaySummary('2026-12-05', '  ');
      expect(loaded.daySummary('2026-12-05'), isNull);
      expect(loaded.daySummary('2026-12-06'), isNull);
    });

    test('факт со всем происхождением переживает перезагрузку', () async {
      final facts = store();
      await decideMunich(facts, FactStatus.confirmed);

      final loaded = store();
      await loaded.load();
      final fact = loaded.facts.single;
      expect(fact.day, '2026-12-05');
      expect(fact.kind, FactKind.location);
      expect(fact.source, FactSource.rules);
      expect(fact.sourceDetail, 'v1');
      expect(fact.confidence, 0.9);
      expect(fact.status, FactStatus.confirmed);
      expect(fact.evidence.single.noteId, 'note-1');
      expect(fact.evidence.single.quote, 'из Мюнхена');
      expect(fact.createdAt, now);
      expect(fact.decidedAt, now);
      final value = FactLocation.fromJson(fact.value);
      expect(value.text, 'Мюнхен, Германия');
      expect(value.places.single.id, 2867714);

      final db = await RecordsDatabase.provider!();
      expect(await db!.readDayFacts(), hasLength(1));
    });
  });

  group('без базы (запасной режим)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      RecordsDatabase.provider = null;
    });

    test('факты хранятся в настройках', () async {
      final facts = store();
      await facts.setUserLocation('2026-12-05', 'Дом');
      final loaded = store();
      await loaded.load();
      expect(loaded.facts.single.source, FactSource.user);
      expect(loaded.locationFor('2026-12-05', const [])!.text, 'Дом');
    });

    test('локация дня: факт важнее #location из текста', () async {
      final note = Note(
        id: 'n1',
        text: '#location: Киев\nутро',
        createdAt: DateTime(2026, 12, 5, 8),
      );
      final facts = store();
      final fromText = facts.locationFor('2026-12-05', [note])!;
      expect(fromText.text, 'Киев');
      expect(fromText.note, same(note));
      expect(fromText.fact, isNull);

      await decideMunich(facts, FactStatus.confirmed);
      final fromFact = facts.locationFor('2026-12-05', [note])!;
      expect(fromFact.text, 'Мюнхен, Германия');
      expect(fromFact.fact!.source, FactSource.rules);
    });

    test('отклонённое не становится локацией', () async {
      final facts = store();
      await decideMunich(facts, FactStatus.rejected);
      expect(facts.locationFor('2026-12-05', const []), isNull);
      expect(facts.forDay('2026-12-05', FactKind.location), hasLength(1));
    });

    test('правка: свой текст, города и источник сохраняются', () async {
      final facts = store();
      await decideMunich(facts, FactStatus.edited, edited: 'Мюнхен, центр');
      final fact = facts.acceptedLocation('2026-12-05')!;
      expect(fact.status, FactStatus.edited);
      expect(FactLocation.fromJson(fact.value).text, 'Мюнхен, центр');
      expect(FactLocation.fromJson(fact.value).places, hasLength(1));
      expect(fact.source, FactSource.rules);
    });

    test('новое решение заменяет прежнее и ссылается на него', () async {
      final facts = store();
      await decideMunich(facts, FactStatus.confirmed);
      final first = facts.acceptedLocation('2026-12-05')!;
      now = now.add(const Duration(hours: 1));
      await facts.setUserLocation('2026-12-05', 'Берлин');
      final second = facts.acceptedLocation('2026-12-05')!;
      expect(FactLocation.fromJson(second.value).text, 'Берлин');
      expect(second.supersedes, first.id);
      expect(facts.facts, hasLength(2), reason: 'история не теряется');
    });
  });
}
