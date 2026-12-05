// lib/features/places/ui/places_page.dart
//
// Вкладка «Локации»: предположения, где вы были, по тексту записей
// («Прибыл в Мюнхен» → «Мюнхен, Германия»). У каждого дня — «Записать»,
// «Изменить» (поправить текст и записать) и «Скрыть». Решение
// сохраняется фактом о дне вместе с происхождением: правила, уверенность,
// записи-основания и время подтверждения. Текст записей не меняется.

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:flutter_test_logger/features/facts/data/facts_store.dart';
import 'package:flutter_test_logger/features/facts/models/day_fact.dart';
import 'package:flutter_test_logger/features/facts/ui/fact_provenance.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/places/data/gazetteer.dart';
import 'package:flutter_test_logger/features/places/data/place_route.dart';
import 'package:flutter_test_logger/features/places/data/place_suggestions.dart';
import 'package:flutter_test_logger/features/places/data/places_repository.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class PlacesPage extends StatefulWidget {
  /// Все записи.
  final List<Note> notes;

  /// Факты о днях: здесь хранятся решения и текущие локации.
  final FactsStore facts;

  /// Словарь и названия стран; по умолчанию — общий репозиторий.
  final PlacesRepository? repository;

  const PlacesPage({
    super.key,
    required this.notes,
    required this.facts,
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
  RouteFormat _format = RouteFormat.byCountry;

  @override
  void initState() {
    super.initState();
    widget.facts.addListener(_rebuild);
    _load();
  }

  @override
  void didUpdateWidget(PlacesPage old) {
    super.didUpdateWidget(old);
    if (old.facts != widget.facts) {
      old.facts.removeListener(_rebuild);
      widget.facts.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.facts.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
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
      loadRouteFormat(),
    ]);
    if (!mounted) return;
    setState(() {
      _gazetteer = results[0] as Gazetteer;
      _format = results[1] as RouteFormat;
    });
  }

  Future<void> _decide(
    PlaceSuggestion s,
    FactStatus status, {
    String? editedText,
  }) {
    return widget.facts.decide(
      day: s.day,
      suggested: s.value,
      source: FactSource.rules,
      sourceDetail: placeRulesVersion,
      confidence: s.confidence,
      evidence: s.evidence,
      status: status,
      editedText: editedText,
    );
  }

  Future<void> _accept(PlaceSuggestion s, {String? editedText}) async {
    await _decide(
      s,
      editedText == null ? FactStatus.confirmed : FactStatus.edited,
      editedText: editedText,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.placesSaved)),
    );
  }

  Future<void> _edit(PlaceSuggestion suggestion) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _EditLocationDialog(initial: suggestion.text),
    );
    final location = result?.trim().replaceAll('\n', ' ');
    if (location == null || location.isEmpty) return;
    await _accept(
      suggestion,
      editedText: location == suggestion.text ? null : location,
    );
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
      facts: widget.facts,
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
    final grey = TextStyle(fontSize: 12, color: Colors.grey.shade600);
    return Card(
      key: ValueKey('place_${s.day}'),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.text, style: theme.textTheme.titleMedium),
                      Text(
                        '${l10n.factByRules(placeRulesVersion)} · '
                        '${l10n.factConfidence((s.confidence * 100).round())}',
                        style: grey,
                      ),
                      Wrap(
                        spacing: 4,
                        children: [
                          for (final p in s.route)
                            if (p.quote != null)
                              Text('«${p.quote}»', style: grey),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (s.current != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.placesCurrent(s.current!.text)),
                    FactProvenance(location: s.current!, notes: widget.notes),
                  ],
                ),
              ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _decide(s, FactStatus.rejected),
                  child: Text(l10n.placesDismiss),
                ),
                TextButton(
                  onPressed: () => _edit(s),
                  child: Text(l10n.placesEdit),
                ),
                FilledButton.tonal(
                  onPressed: () => _accept(s),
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
