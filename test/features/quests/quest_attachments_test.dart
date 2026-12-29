// Вложения квестов: JSON, шифрованное хранение PDF, удаление с квестом.

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/db_key_store.dart';
import 'package:flutter_test_logger/features/quests/data/quest_photos.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';

void main() {
  late Directory dir;
  late QuestPhotos saved;
  final bytes = Uint8List.fromList(List.generate(3000, (i) => i % 200));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('quest_attach_');
    saved = QuestPhotos.instance;
    QuestPhotos.instance = QuestPhotos(
      directory: dir,
      keys: MemoryDbKeyStore(),
    );
  });
  tearDown(() {
    QuestPhotos.instance = saved;
    dir.deleteSync(recursive: true);
  });

  test('JSON: вложения пишутся, только если есть; битые пропускаются', () {
    final q = Quest(
      id: 'a',
      title: 'a',
      folderId: '',
      attachments: const [QuestAttachment(file: 'x.pdf.enc', name: 'Чек.pdf')],
      createdAt: DateTime(2026, 1, 1),
    );
    final back = Quest.fromJson(q.toJson());
    expect(back.attachments, q.attachments);
    expect(
      q.copyWith(attachments: const []).toJson().containsKey('attachments'),
      isFalse,
    );
    final broken = q.toJson()
      ..['attachments'] = [
        1,
        {'file': 'f'},
        'x',
      ];
    expect(Quest.fromJson(broken).attachments, isEmpty);
  });

  test('PDF хранится зашифрованным и читается обратно', () async {
    final file = await QuestPhotos.instance.add(
      bytes,
      encrypt: true,
      extension: 'pdf',
    );
    expect(file, endsWith('.pdf.enc'));
    expect(File('${dir.path}/$file').readAsBytesSync(), isNot(bytes));
    expect(await QuestPhotos.instance.read(file), bytes);
  });

  test('удаление квеста стирает файлы вложений', () async {
    final file = await QuestPhotos.instance.add(
      bytes,
      encrypt: true,
      extension: 'pdf',
    );
    final store = QuestsStore();
    await store.load();
    store.addQuest(
      Quest(
        id: 'q',
        title: 'Гарантия',
        folderId: '',
        attachments: [QuestAttachment(file: file, name: 'Чек.pdf')],
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    store.deleteQuest('q');
    for (var i = 0; i < 50 && File('${dir.path}/$file').existsSync(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(File('${dir.path}/$file').existsSync(), isFalse);
  });
}
