// lib/features/quests/ui/quest_search_page.dart
//
// Поиск по квестам: по названию, заметкам, тегам и коду («Q-12» или «12»).
// Ищет по всем папкам; нажатие открывает квест на правку.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_edit_page.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

/// Квесты, подходящие под [query]: все слова запроса должны найтись
/// в названии, заметках, тегах или коде (без учёта регистра).
List<Quest> searchQuests(List<Quest> quests, String query) {
  final words = query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return const [];
  bool matches(Quest q, String word) {
    final code = q.code.toLowerCase();
    if (code.isNotEmpty && (code.contains(word) || '${q.number}' == word)) {
      return true;
    }
    return q.title.toLowerCase().contains(word) ||
        q.notes.toLowerCase().contains(word) ||
        q.tags.any((t) => t.toLowerCase().contains(word));
  }

  return [
    for (final q in quests)
      if (words.every((w) => matches(q, w))) q,
  ];
}

class QuestSearchPage extends StatefulWidget {
  const QuestSearchPage({super.key, required this.store});

  final QuestsStore store;

  @override
  State<QuestSearchPage> createState() => _QuestSearchPageState();
}

class _QuestSearchPageState extends State<QuestSearchPage> {
  String _query = '';

  Future<void> _open(Quest quest) async {
    final store = widget.store;
    final result = await Navigator.push<Quest>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QuestEditPage(quest: quest, knownTags: store.allTags, store: store),
      ),
    );
    if (result != null) {
      store.updateQuest(result.copyWith(updatedAt: DateTime.now()));
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final found = searchQuests(widget.store.quests, _query);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const Key('quest_search_input'),
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.questSearchHint,
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      body: _query.trim().isEmpty
          ? const SizedBox.shrink()
          : found.isEmpty
          ? Center(child: Text(l10n.questSearchNothing))
          : ListView(
              children: [
                for (final q in found)
                  ListTile(
                    key: Key('quest_found_${q.id}'),
                    leading: q.isCompleted
                        ? const Icon(Icons.check_circle_outline)
                        : const Icon(Icons.flag_outlined),
                    title: Text(q.title),
                    subtitle: Text(
                      [
                        if (q.code.isNotEmpty) q.code,
                        if (q.folderId != Quest.rootFolderId)
                          widget.store.folderPath(q.folderId),
                        if (q.tags.isNotEmpty) q.tags.join(', '),
                      ].join(' · '),
                    ),
                    onTap: () => _open(q),
                  ),
              ],
            ),
    );
  }
}
