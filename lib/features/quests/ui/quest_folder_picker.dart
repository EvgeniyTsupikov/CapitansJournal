// lib/features/quests/ui/quest_folder_picker.dart
//
// Выбор папки для квеста: «Без папки» (первый экран) и все папки
// по дереву с отступом по вложенности. Текущая папка отмечена галочкой.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// id выбранной папки ([Quest.rootFolderId] — без папки); null — отмена.
///
/// [exclude] — папки, которых нет в списке (при переносе папки — она сама
/// и вложенные в неё); [title] — заголовок окна.
Future<String?> pickQuestFolder(
  BuildContext context,
  QuestsStore store, {
  required String current,
  Set<String> exclude = const {},
  String? title,
}) {
  final l10n = AppLocalizations.of(context)!;
  Widget option(String id, String name, int depth, IconData icon) {
    final selected = id == current;
    return ListTile(
      key: Key('quest_folder_option_${id.isEmpty ? 'root' : id}'),
      contentPadding: EdgeInsets.only(left: 24.0 + depth * 20, right: 16),
      leading: Icon(icon),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: selected ? const Icon(Icons.check) : null,
      selected: selected,
      onTap: () => Navigator.pop(context, id),
    );
  }

  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title ?? l10n.questMoveTitle),
      contentPadding: const EdgeInsets.only(top: 12, bottom: 8),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            option(Quest.rootFolderId, l10n.questsWithoutFolder, 0,
                Icons.home_outlined),
            for (final folder in store.foldersByTree)
              if (!exclude.contains(folder.id))
                option(folder.id, folder.name, store.folderDepth(folder.id) + 1,
                  Icons.folder_outlined),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
      ],
    ),
  );
}
