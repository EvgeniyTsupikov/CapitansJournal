// lib/features/places/ui/places_page.dart
//
// Вкладка «Локации»: предположения, где вы были, по тексту записей
// («Прибыл в Мюнхен» → «Мюнхен, Германия»). У каждого дня — «Записать»
// (в `#location:` дня), «Изменить» (поправить текст и записать) и
// «Скрыть». Пока вы не подтвердили, локация дня не меняется.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_test_logger/features/calendar/data/calendar_notes.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/places/data/gazetteer.dart';
import 'package:flutter_test_logger/features/places/data/place_route.dart';
import 'package:flutter_test_logger/features/places/data/place_suggestions.dart';
import 'package:flutter_test_logger/features/places/data/places_repository.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class PlacesPage extends StatefulWidget {
  /// Все записи.
  final List<Note> notes;

  /// Сохранить новый текст записи (локация дня).
  final void Function(Note note, String text) onNoteTextChanged;

  /// Словарь и названия стран; по умолчанию — общий репозиторий.
  final PlacesRepository? repository;

  const PlacesPage({
    super.key,
    required this.notes,
    required this.onNoteTextChanged,
    this.repository,
  });

  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends State<PlacesPage> {
  PlacesRepository get _repo => widget.repository ?? PlacesRepository.instance;

  Gazetteer? _gazetteer;
  String Function(String code)? _countryName;
  String? _countryLocale;
  PlaceDecisions _decisions = PlaceDecisions();
  RouteFormat _format = RouteFormat.byCountry;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = AppLocalizations.of(context)!.localeName;
    if (locale != _countryLocale) {
      _countryLocale = locale;
      _repo.countryNames(locale).then((names) {
        if (mounted) setState(() => _countryName = names);
      });
    }
  }

  Future<void> _load() async {
    final results = await Future.wait([
      _repo.gazetteer(),
      PlaceDecisions.load(),
      loadRouteFormat(),
    ]);
    if (!mounted) return;
    setState(() {
      _gazetteer = results[0] as Gazetteer;
      _decisions = results[1] as PlaceDecisions;
      _format = results[2] as RouteFormat;
    });
  }

  Future<void> _accept(PlaceSuggestion suggestion, String location) async {
    final change = applyLocation(suggestion.notes, location);
    if (change != null) widget.onNoteTextChanged(change.note, change.text);
    await _decisions.decide(suggestion);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.placesSaved)),
    );
  }

  Future<void> _dismiss(PlaceSuggestion suggestion) async {
    await _decisions.decide(suggestion);
    if (mounted) setState(() {});
  }

  Future<void> _edit(PlaceSuggestion suggestion) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _EditLocationDialog(initial: suggestion.text),
    );
    final location = result?.trim().replaceAll('\n', ' ');
    if (location == null || location.isEmpty) return;
    await _accept(suggestion, location);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gazetteer = _gazetteer;
    final countryName = _countryName;
    if (gazetteer == null || countryName == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n.placesLoading),
          ],
        ),
      );
    }

    final suggestions = placeSuggestions(
      widget.notes,
      gazetteer,
      format: _format,
      countryName: countryName,
      decisions: _decisions.decided,
    );
    if (suggestions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.placesEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text(
            l10n.placesHint,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
        for (final s in suggestions) _card(l10n, s),
      ],
    );
  }

  Widget _card(AppLocalizations l10n, PlaceSuggestion s) {
    final theme = Theme.of(context);
    return Card(
      key: ValueKey('place_${s.date.toIso8601String()}'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat.yMMMMEEEEd(l10n.localeName).format(s.date),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2, right: 8),
                  child: Icon(Icons.place_outlined, size: 20),
                ),
                Expanded(
                  child: Text(s.text, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            if (s.current != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 28),
                child: Text(
                  l10n.placesCurrent(s.current!),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _dismiss(s),
                  child: Text(l10n.placesDismiss),
                ),
                TextButton(
                  onPressed: () => _edit(s),
                  child: Text(l10n.placesEdit),
                ),
                FilledButton.tonal(
                  onPressed: () => _accept(s, s.text),
                  child: Text(l10n.placesAccept),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Правка предложенной локации перед записью.
class _EditLocationDialog extends StatefulWidget {
  const _EditLocationDialog({required this.initial});

  final String initial;

  @override
  State<_EditLocationDialog> createState() => _EditLocationDialogState();
}

class _EditLocationDialogState extends State<_EditLocationDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.placesEditTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: null,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
