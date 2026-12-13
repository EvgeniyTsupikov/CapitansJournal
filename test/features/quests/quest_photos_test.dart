import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/db_key_store.dart';
import 'package:flutter_test_logger/features/quests/data/quest_photos.dart';
import 'package:flutter_test_logger/features/quests/data/quest_settings.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';

void main() {
  late Directory dir;
  late QuestPhotos photos;
  final bytes = Uint8List.fromList(List.generate(5000, (i) => i % 251));

  setUp(() {
    dir = Directory.systemTemp.createTempSync('quest_photos_');
    photos = QuestPhotos(directory: dir, keys: MemoryDbKeyStore());
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('зашифрованное фото: на диске не снимок, читается обратно', () async {
    final name = await photos.add(bytes, encrypt: true, extension: 'png');
    expect(QuestPhotos.isEncrypted(name), isTrue);
    final onDisk = File('${dir.path}/$name').readAsBytesSync();
    expect(onDisk, isNot(bytes));
    expect(onDisk.length, greaterThan(bytes.length));
    expect(await photos.read(name), bytes);
  });

  test('обычное фото: лежит как есть', () async {
    final name = await photos.add(bytes, encrypt: false);
    expect(QuestPhotos.isEncrypted(name), isFalse);
    expect(File('${dir.path}/$name').readAsBytesSync(), bytes);
    expect(await photos.read(name), bytes);
  });

  test('чужой ключ или повреждённый файл — null, не исключение', () async {
    final name = await photos.add(bytes, encrypt: true);
    final other = QuestPhotos(directory: dir, keys: MemoryDbKeyStore('a' * 64));
    expect(await other.read(name), isNull);
    File('${dir.path}/$name').writeAsBytesSync([1, 2, 3]);
    expect(await photos.read(name), isNull);
  });

  test('нет файла и недопустимое имя — null; delete не падает', () async {
    expect(await photos.read('нет.jpg'), isNull);
    expect(await photos.read('../x.jpg'), isNull);
    await photos.delete('нет.jpg');
    final name = await photos.add(bytes, encrypt: false);
    await photos.delete(name);
    expect(File('${dir.path}/$name').existsSync(), isFalse);
  });

  test('фото квеста сохраняются в JSON и копируются', () {
    final q = Quest(
      id: '1',
      title: 'q',
      folderId: '',
      photos: ['a.jpg', 'b.jpg.enc'],
      createdAt: DateTime(2026),
    );
    expect(Quest.fromJson(q.toJson()).photos, ['a.jpg', 'b.jpg.enc']);
    expect(q.copyWith(title: 'x').photos, q.photos);
    expect(q.copyWith(photos: []).toJson().containsKey('photos'), isFalse);
  });

  test('настройка шифрования фото: по умолчанию вкл., сохраняется', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = QuestSettings();
    expect(settings.encryptPhotos, isTrue);
    await settings.update((s) => s.encryptPhotos = false);
    final loaded = QuestSettings();
    await loaded.load();
    expect(loaded.encryptPhotos, isFalse);
  });
}
