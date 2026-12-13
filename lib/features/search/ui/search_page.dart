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
import 'package:flutter_test_logger/features/search/data/note_search.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, required this.notes, this.actions});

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
            hintText: l10n.searchHint,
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
        listenable: widget.notes,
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
    if (matches.isEmpty) {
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
    return ListView.builder(
      itemCount: matches.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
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
            style: TextStyle(
              fontSize: 13,
              color: theme.colorScheme.primary,
            ),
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
