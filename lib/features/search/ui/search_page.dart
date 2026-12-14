// lib/features/search/ui/search_page.dart
//
// Поиск по записям (лупа в шапке): строка поиска, сколько найдено и
// список — дата, время и кусок текста с подсвеченными словами, новые
// сверху. Нажатие — запись целиком (с меню действий, как в «Архиве»).

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/notes/data/notes_controller.dart';
import 'package:flutter_test_logger/features/notes/ui/day_section.dart';
import 'package:flutter_test_logger/features/notes/ui/note_view_page.dart';
import 'package:flutter_test_logger/features/archive/ui/quest_preview_dialog.dart';
import 'package:flutter_test_logger/features/exercises/data/exercises_store.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_edit_page.dart';
import 'package:flutter_test_logger/features/quests/ui/quest_search_page.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/search/data/global_search.dart';
import 'package:flutter_test_logger/features/search/data/note_search.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    required this.notes,
    this.actions,
    this.quests,
    this.routines,
    this.exercises,
  });

  /// Если переданы — поиск идёт и по ним (единый поиск).
  final QuestsStore? quests;
  final RoutinesStore? routines;
  final ExercisesStore? exercises;

  final NotesController notes;
  final NoteActions? actions;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool get _everywhere =>
      widget.quests != null ||
      widget.routines != null ||
      widget.exercises != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          key: const Key('search_field'),
          controller: _query,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: _everywhere ? l10n.searchHintAll : l10n.searchHint,
            border: InputBorder.none,
          ),
          onChanged: (_) => setState(() {}),
        ),
        actions: [
          if (_query.text.isNotEmpty)
            IconButton(
              key: const Key('search_clear'),
              tooltip: l10n.searchClear,
              icon: const Icon(Icons.close),
              onPressed: () => setState(_query.clear),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.notes,
          widget.quests,
          widget.routines,
          widget.exercises,
        ]),
        builder: (context, _) => _results(context, l10n),
      ),
    );
  }

  Widget _results(BuildContext context, AppLocalizations l10n) {
    final grey = TextStyle(color: Colors.grey.shade600);
    if (searchTerms(_query.text).isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l10n.searchStart, style: grey),
      );
    }
    final matches = searchNotes(widget.notes.notes, _query.text);
    final quests = widget.quests == null
        ? const <Quest>[]
        : searchQuests(widget.quests!.quests, _query.text);
    final routines = widget.routines == null
        ? const []
        : searchRoutines(widget.routines!.routines, _query.text);
    final exercises = widget.exercises == null
        ? const []
        : searchExercises(widget.exercises!.exercises, _query.text);
    final others = quests.length + routines.length + exercises.length;
    if (matches.isEmpty && others == 0) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          l10n.searchNothing,
          key: const Key('search_nothing'),
          style: grey,
        ),
      );
    }
    final theme = Theme.of(context);
    final mark = TextStyle(
      backgroundColor: theme.colorScheme.primaryContainer,
      color: theme.colorScheme.onPrimaryContainer,
    );
    Widget section(String key, String title, int count, List<Widget> tiles) =>
        tiles.isEmpty
        ? const SizedBox.shrink()
        : Column(
            key: Key(key),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  '$title · $count',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              ...tiles,
            ],
          );
    final extra = [
      section('search_quests', l10n.tabQuests, quests.length, [
        for (final q in quests)
          ListTile(
            key: Key('search_quest_${q.id}'),
            title: Text(q.title),
            subtitle: q.isCompleted ? Text(l10n.questDone) : null,
            onTap: () =>
                showQuestPreview(context, q, onEdit: () => _editQuest(q)),
          ),
      ]),
      section('search_routines', l10n.archiveRoutines, routines.length, [
        for (final r in routines)
          ListTile(
            key: Key('search_routine_${r.id}'),
            title: Text(r.title),
            subtitle: r.steps.isEmpty
                ? null
                : Text(
                    r.steps.join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
          ),
      ]),
      section(
        'search_exercises',
        l10n.searchSectionExercises,
        exercises.length,
        [
          for (final e in exercises)
            ListTile(
              key: Key('search_exercise_${e.id}'),
              title: Text(e.name),
              subtitle: e.description.isEmpty
                  ? null
                  : Text(
                      e.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
        ],
      ),
    ];
    return ListView.builder(
      itemCount: matches.length + 1 + extra.length,
      itemBuilder: (context, index) {
        if (index > matches.length) return extra[index - matches.length - 1];
        if (index == 0) {
          if (matches.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              l10n.searchFound(matches.length),
              key: const Key('search_count'),
              style: grey,
            ),
          );
        }
        final match = matches[index - 1];
        final (snippet, ranges) = searchSnippet(match.note.text, match.ranges);
        return ListTile(
          key: Key('search_result_${index - 1}'),
          title: Text(
            formatDateTime(match.note.createdAt),
            style: TextStyle(fontSize: 13, color: theme.colorScheme.primary),
          ),
          subtitle: Text.rich(
            _highlighted(snippet, ranges, mark),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => NoteViewPage(
                note: match.note,
                actions: widget.actions,
                notes: widget.notes,
                highlight: match.ranges,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _editQuest(Quest quest) async {
    final store = widget.quests!;
    final result = await Navigator.push<Quest>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QuestEditPage(quest: quest, knownTags: store.allTags, store: store),
      ),
    );
    if (result != null) {
      store.updateQuest(result.copyWith(updatedAt: DateTime.now()));
    }
  }

  static TextSpan _highlighted(
    String text,
    List<(int, int)> ranges,
    TextStyle mark,
  ) {
    final spans = <TextSpan>[];
    var at = 0;
    for (final (start, end) in ranges) {
      if (start < at || end > text.length) continue;
      spans.add(TextSpan(text: text.substring(at, start)));
      spans.add(TextSpan(text: text.substring(start, end), style: mark));
      at = end;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return TextSpan(children: spans);
  }
}
