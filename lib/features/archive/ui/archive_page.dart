// lib/features/archive/ui/archive_page.dart
//
// Вкладка «Архив»: другой взгляд на те же данные, в остальных вкладках
// ничего не пропадает.
//  - «Записи»: все записи деревом год → месяц → день и поиск по тексту.
//    Долгое нажатие на запись — то же меню, что во вкладке «Заметки».
//  - «Квесты»: выполненные квесты по папкам, только просмотр.
//  - «БАДы»: справочник категорий и веществ (добавляется вручную), у
//    вещества — сколько раз и когда последний раз принималось.

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:flutter_test_logger/core/storage/data_restored.dart';
import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/archive/data/archive_counters.dart';
import 'package:flutter_test_logger/features/archive/data/archive_notes.dart';
import 'package:flutter_test_logger/features/archive/ui/quest_preview_dialog.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/notes/ui/day_section.dart';
import 'package:flutter_test_logger/features/quests/data/quests_store.dart';
import 'package:flutter_test_logger/features/quests/models/quest.dart';
import 'package:flutter_test_logger/features/supplements/data/supplements_store.dart';
import 'package:flutter_test_logger/features/supplements/ui/supplements_view.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

enum _Section { notes, quests, supplements }

class ArchivePage extends StatefulWidget {
  /// Все записи.
  final List<Note> notes;

  /// Действия с записью (правка, копирование, дата, время, удаление).
  final NoteActions actions;

  /// Хранилище квестов; по умолчанию — общее хранилище приложения.
  final QuestsStore? questsStore;

  /// Справочник БАДов (общий с кнопкой «Принял БАД»); null — свой.
  final SupplementsStore? supplements;

  const ArchivePage({
    super.key,
    required this.notes,
    required this.actions,
    this.questsStore,
    this.supplements,
  });

  @override
  State<ArchivePage> createState() => _ArchivePageState();
}

class _ArchivePageState extends State<ArchivePage> {
  late final QuestsStore _quests = widget.questsStore ?? QuestsStore();
  late final SupplementsStore _supplements =
      widget.supplements ?? (SupplementsStore()..load());
  final TextEditingController _search = TextEditingController();
  _Section _section = _Section.notes;
  ArchiveCounterSettings _counters = ArchiveCounterSettings();

  @override
  void initState() {
    super.initState();
    _quests.addListener(_rebuild);
    // Вкладка строится заново при каждом переходе на неё, поэтому
    // выполненные квесты всегда свежие.
    _quests.load();
    dataRestored.addListener(_reloadQuests);
    _search.addListener(_rebuild);
    // Настройка читается при каждом переходе на вкладку.
    ArchiveCounterSettings.load().then((value) {
      if (mounted) setState(() => _counters = value);
    });
  }

  void _reloadQuests() => _quests.load();

  @override
  void dispose() {
    dataRestored.removeListener(_reloadQuests);
    _quests.removeListener(_rebuild);
    _search.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: SegmentedButton<_Section>(
            segments: [
              ButtonSegment(
                value: _Section.notes,
                icon: const Icon(Icons.notes),
                label: Text(l10n.archiveNotes),
              ),
              ButtonSegment(
                value: _Section.quests,
                icon: const Icon(Icons.task_alt),
                label: Text(l10n.archiveQuests),
              ),
              ButtonSegment(
                value: _Section.supplements,
                icon: const Icon(Icons.medication_outlined),
                label: Text(l10n.archiveSupplements),
              ),
            ],
            selected: {_section},
            onSelectionChanged: (selection) =>
                setState(() => _section = selection.first),
          ),
        ),
        Expanded(
          child: switch (_section) {
            _Section.notes => _notesView(l10n),
            _Section.quests => _questsView(l10n),
            _Section.supplements => SupplementsView(
              store: _supplements,
              notes: widget.notes,
              actions: widget.actions,
            ),
          },
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // Записи
  // ─────────────────────────────────────────────

  Widget _notesView(AppLocalizations l10n) {
    final query = _search.text;
    final Widget body;
    if (widget.notes.isEmpty) {
      body = _hint(l10n.archiveEmpty);
    } else if (query.trim().isNotEmpty) {
      final days = archiveDays(searchNotes(widget.notes, query));
      body = days.isEmpty
          ? _hint(l10n.archiveNothingFound)
          : _searchResults(days);
    } else {
      body = _tree(l10n, archiveTree(widget.notes));
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              hintText: l10n.archiveSearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                      onPressed: _search.clear,
                    ),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        Expanded(child: body),
      ],
    );
  }

  /// Год → месяц → день. Свежий год и месяц раскрыты сразу.
  Widget _tree(AppLocalizations l10n, List<ArchiveYear> years) {
    return ListView(
      key: const PageStorageKey('archive_tree'),
      children: [
        for (var y = 0; y < years.length; y++)
          ExpansionTile(
            key: PageStorageKey('archive_year_${years[y].year}'),
            initiallyExpanded: y == 0,
            title: Text(
              '${years[y].year}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: _counts(l10n, {
              ArchiveCounter.months: years[y].months.length,
              ArchiveCounter.days: years[y].dayCount,
              ArchiveCounter.notes: years[y].noteCount,
            }),
            children: [
              for (var m = 0; m < years[y].months.length; m++)
                _monthTile(
                  l10n,
                  years[y].months[m],
                  expanded: y == 0 && m == 0,
                ),
            ],
          ),
      ],
    );
  }

  Widget _monthTile(
    AppLocalizations l10n,
    ArchiveMonth month, {
    required bool expanded,
  }) {
    return ExpansionTile(
      key: PageStorageKey('archive_month_${month.year}_${month.month}'),
      initiallyExpanded: expanded,
      tilePadding: const EdgeInsets.only(left: 32, right: 16),
      title: Text(l10n.monthName('${month.month}')),
      trailing: _counts(l10n, {
        ArchiveCounter.days: month.days.length,
        ArchiveCounter.notes: month.noteCount,
      }),
      children: [
        for (final day in month.days)
          ExpansionTile(
            key: PageStorageKey('archive_day_${dayKey(day.date)}'),
            tilePadding: const EdgeInsets.only(left: 48, right: 16),
            title: Text(_dayTitle(l10n, day.date)),
            trailing: _count(l10n.noteCount(day.notes.length)),
            children: [for (final note in day.notes) _noteTile(note)],
          ),
      ],
    );
  }

  /// Результаты поиска: найденные записи под заголовками дней.
  Widget _searchResults(List<ArchiveDay> days) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      children: [
        for (final day in days) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              DateFormat.yMMMMEEEEd(l10n.localeName).format(day.date),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          for (final note in day.notes) _noteTile(note),
        ],
      ],
    );
  }

  /// Видимые счётчики по порядку из настроек: «4 месяца, 87 дней, 807
  /// записей». Если все скрыты — стрелка раскрытия, как обычно.
  Widget? _counts(AppLocalizations l10n, Map<ArchiveCounter, int> values) {
    final parts = [
      for (final c in _counters.visible)
        if (values[c] case final n?)
          switch (c) {
            ArchiveCounter.months => l10n.monthCount(n),
            ArchiveCounter.days => l10n.dayCount(n),
            ArchiveCounter.notes => l10n.noteCount(n),
          },
    ];
    return parts.isEmpty ? null : _count(parts.join(', '));
  }

  String _dayTitle(AppLocalizations l10n, DateTime date) =>
      DateFormat.MMMMEEEEd(l10n.localeName).format(date);

  Widget _noteTile(Note note) {
    void open() => showNoteActions(context, note, widget.actions);
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 64, right: 16),
      leading: Text(
        formatTime(note.createdAt),
        style: TextStyle(color: Theme.of(context).colorScheme.primary),
      ),
      title: Text(note.text),
      onTap: open,
      onLongPress: open,
    );
  }

  // ─────────────────────────────────────────────
  // Выполненные квесты
  // ─────────────────────────────────────────────

  Widget _questsView(AppLocalizations l10n) {
    final groups = [
      for (final folder in _quests.folders)
        (
          folder.name,
          _quests.questsIn(folder.id).where((q) => q.isCompleted).toList(),
        ),
    ].where((group) => group.$2.isNotEmpty).toList();

    if (groups.isEmpty) return _hint(l10n.archiveNoCompletedQuests);

    return ListView(
      children: [
        for (final (folderName, quests) in groups) ...[
          ListTile(
            leading: const Icon(Icons.folder),
            title: Text(
              folderName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: _count(l10n.questCount(quests.length)),
          ),
          for (final quest in quests) _questTile(l10n, quest),
        ],
      ],
    );
  }

  Widget _questTile(AppLocalizations l10n, Quest quest) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 32, right: 16),
      leading: const Icon(Icons.check_circle, color: Colors.green),
      title: Text(quest.title.isEmpty ? l10n.untitled : quest.title),
      subtitle: quest.notes.isEmpty
          ? null
          : Text(quest.notes, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () => showQuestPreview(context, quest),
    );
  }

  // ─────────────────────────────────────────────

  Widget _count(String text) =>
      Text(text, style: TextStyle(fontSize: 12, color: Colors.grey.shade600));

  Widget _hint(String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
      ),
    ),
  );
}
