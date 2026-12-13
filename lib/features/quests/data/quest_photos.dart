// lib/features/quests/data/quest_photos.dart
//
// Фото квестов — файлы в папке `quest_photos` рядом с данными приложения.
// Зашифрованные (расширение `.enc`): AES-256-GCM, ключ случайный, лежит в
// Keystore (отдельный от ключа базы). Незашифрованные — обычные файлы.
// Читаем по расширению, поэтому переключатель в настройках касается только
// новых фото, а старые остаются читаемыми.

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path_provider/path_provider.dart';

import 'package:flutter_test_logger/core/storage/db_key_store.dart';

class QuestPhotos {
  QuestPhotos({
    this.directory,
    this.keys = const SecureDbKeyStore(name: 'quest_photos_key'),
  });

  /// Общий экземпляр приложения.
  static QuestPhotos instance = QuestPhotos();

  /// Папка с фото; null — `quest_photos` в документах приложения.
  final Directory? directory;
  final DbKeyStore keys;

  static const String _encryptedSuffix = '.enc';
  static final AesGcm _cipher = AesGcm.with256bits();

  static bool isEncrypted(String name) => name.endsWith(_encryptedSuffix);

  Future<Directory> _dir() async {
    final base =
        directory ??
        Directory(
          '${(await getApplicationDocumentsDirectory()).path}/quest_photos',
        );
    return base.create(recursive: true);
  }

  /// Файл по имени; имя без пути — защита от выхода из папки.
  Future<File> _file(String name) async {
    if (name.contains('/') || name.contains('\\') || name.contains('..')) {
      throw ArgumentError('Недопустимое имя фото');
    }
    return File('${(await _dir()).path}/$name');
  }

  Future<SecretKey> _key() async {
    final hex = await keys.read() ?? await keys.create();
    return SecretKey([
      for (var i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ]);
  }

  static String _newName(String extension, bool encrypt) {
    final random = Random.secure();
    final id = [
      for (var i = 0; i < 12; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    final ext = RegExp(r'^[a-z0-9]{1,5}$').hasMatch(extension)
        ? extension
        : 'jpg';
    return '$id.$ext${encrypt ? _encryptedSuffix : ''}';
  }

  /// Сохраняет снимок и возвращает его имя.
  Future<String> add(
    Uint8List bytes, {
    required bool encrypt,
    String extension = 'jpg',
  }) async {
    final name = _newName(extension.toLowerCase(), encrypt);
    final data = encrypt
        ? Uint8List.fromList(
            (await _cipher.encrypt(
              bytes,
              secretKey: await _key(),
            )).concatenation(),
          )
        : bytes;
    await (await _file(name)).writeAsBytes(data, flush: true);
    return name;
  }

  /// Содержимое снимка; null — файла нет (например, после восстановления
  /// копии на другом телефоне) или его не удалось расшифровать.
  Future<Uint8List?> read(String name) async {
    try {
      final file = await _file(name);
      if (!await file.exists()) return null;
      final data = await file.readAsBytes();
      if (!isEncrypted(name)) return data;
      final box = SecretBox.fromConcatenation(
        data,
        nonceLength: _cipher.nonceLength,
        macLength: _cipher.macAlgorithm.macLength,
      );
      return Uint8List.fromList(
        await _cipher.decrypt(box, secretKey: await _key()),
      );
    } on Object {
      return null;
    }
  }

  /// Удаляет файл; отсутствие файла — не ошибка.
  Future<void> delete(String name) async {
    try {
      final file = await _file(name);
      if (await file.exists()) await file.delete();
    } on Object {
      // Фото уже нет или папка недоступна — квесту это не мешает.
    }
  }

  Future<void> deleteAll(Iterable<String> names) async {
    for (final name in names) {
      await delete(name);
    }
  }
}
