// lib/features/quests/ui/quest_photo_view.dart
//
// Фото квеста: превью в редакторе и просмотр на весь экран с кнопкой
// «Убрать». Читает файл через QuestPhotos (расшифровывает при необходимости).

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/quests/data/quest_photos.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class QuestPhotoImage extends StatelessWidget {
  const QuestPhotoImage({
    super.key,
    required this.name,
    this.thumbnail = false,
  });

  final String name;

  /// Маленькое превью: картинка декодируется в уменьшенном размере.
  final bool thumbnail;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: QuestPhotos.instance.read(name),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        final bytes = snapshot.data;
        if (bytes == null) {
          return const Center(child: Icon(Icons.broken_image_outlined));
        }
        return Image.memory(
          bytes,
          fit: thumbnail ? BoxFit.cover : BoxFit.contain,
          cacheWidth: thumbnail ? 264 : null,
          errorBuilder: (_, __, ___) =>
              const Center(child: Icon(Icons.broken_image_outlined)),
        );
      },
    );
  }
}

/// Просмотр фото; закрывается с `true`, если фото попросили убрать.
class QuestPhotoViewer extends StatelessWidget {
  const QuestPhotoViewer({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.questPhotos),
        actions: [
          IconButton(
            key: const Key('quest_photo_remove'),
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.questPhotoRemove,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
      body: InteractiveViewer(
        child: Center(child: QuestPhotoImage(name: name)),
      ),
    );
  }
}
