// test/core/storage/db_list_store_test.dart
//
// Перенос списков из JSON в базу и запасной режим.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/db_list_store.dart';
import 'package:flutter_test_logger/core/storage/records_database.dart';
import 'package:flutter_test_logger/features/export/data/backup_data.dart';
import 'package:flutter_test_logger/features/notes/data/notes_repository.dart';

import '../../helpers/in_memory_notes.dart';

class _Item {
  _Item(this.name);
  final String name;
  Map<String, dynamic> toJson() => {'name': name};
  static _Item fromJson(Map<String, dynamic> json) => _Item(json['name']);
}

const _store = DbListStore<_Item>(
  key: 'items_json',
  fromJson: _Item.fromJson,
  toJson: _toJson,
);
Map<String, dynamic> _toJson(_Item i) => i.toJson();

Future<List<String>?> _names() async =>
    (await _store.load())?.map((i) => i.name).toList();

Future<String?> _json() async =>
    (await SharedPreferences.getInstance()).getString('items_json');

/// База, которая не читается.
class _BrokenDatabase implements RecordsDatabase {
  final written = <String, List<String>>{};
  @override
  Future<List<String>> readCollection(String c) => throw StateError('broken');
  @override
  Future<void> writeCollection(String c, List<String> items) async =>
      written[c] = items;
  @override
  Future<List<String>> collectionNames() async => [];
  @override
  Future<List<Map<String, Object?>>> readDayFacts() async => [];
  @override
  Future<void> insertDayFact(Map<String, Object?> fact) async {}
  @override
  Future<String?> getMetadata(String key) async => 'true';
  @override
  Future<void> setMetadata(String key, String value) async {}
}

void main() {
  group('с базой', () {
    useInMemoryNotes();

    test('список из JSON переносится в базу, JSON не меняется', () async {
      final legacy = jsonEncode([
        {'name': 'a'},
        {'name': 'b'},
      ]);
      SharedPreferences.setMockInitialValues({'items_json': legacy});

      expect(await _names(), ['a', 'b']);
      await _store.save([_Item('c')]);

      expect(await _names(), ['c']);
      expect(await _json(), legacy);
      final db = await NotesRepository.instance.recordsDatabase();
      expect(await db!.readCollection('items_json'), ['{"name":"c"}']);
    });

    test('перенос один раз: позже JSON уже не читается', () async {
      SharedPreferences.setMockInitialValues({
        'items_json': jsonEncode([
          {'name': 'a'}
        ]),
      });
      expect(await _names(), ['a']);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('items_json', jsonEncode([]));
      expect(await _names(), ['a']);
    });

    test('без JSON и сохранений — null (значения по умолчанию)', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await _names(), isNull);
      await _store.save([]);
      expect(await _names(), isEmpty);
      expect(await _json(), isNull);
    });

    test('резервная копия берёт списки из базы под прежними ключами',
        () async {
      SharedPreferences.setMockInitialValues({
        'items_json': jsonEncode([
          {'name': 'old'}
        ]),
        'isDarkTheme': true,
      });
      await _store.load();
      await _store.save([_Item('new')]);

      final backup = await collectBackup([]);
      expect(jsonDecode(backup['items_json'] as String), [
        {'name': 'new'}
      ]);
      expect(backup['isDarkTheme'], true);
    });
  });

  group('без базы', () {
    setUp(() {
      DbListStore.resetForTests();
      RecordsDatabase.provider = null;
    });

    test('читает и пишет JSON, как раньше', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await _names(), isNull);
      await _store.save([_Item('x')]);
      expect(jsonDecode((await _json())!), [
        {'name': 'x'}
      ]);
      expect(await _names(), ['x']);
    });

    test('если база не читается — до перезапуска только JSON', () async {
      final broken = _BrokenDatabase();
      RecordsDatabase.provider = () async => broken;
      SharedPreferences.setMockInitialValues({
        'items_json': jsonEncode([
          {'name': 'a'}
        ]),
      });

      expect(await _names(), ['a']);
      await _store.save([_Item('b')]);

      expect(broken.written, isEmpty);
      expect(jsonDecode((await _json())!), [
        {'name': 'b'}
      ]);
    });
  });
}
