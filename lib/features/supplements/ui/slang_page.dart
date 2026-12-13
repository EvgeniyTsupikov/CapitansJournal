// lib/features/supplements/ui/slang_page.dart
//
// Архив → «БАДы» → «Словарь сленга»: свои сокращения веществ («м» →
// Магний) и слова приёма («зарядил»). Вверху — «Проверить фразу»: что
// найдётся в записи с таким текстом. Встроенные слова приёма показаны
// подсказкой (их не удалить).

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/supplements/data/intake_matcher.dart';
import 'package:flutter_test_logger/features/supplements/data/supplements_store.dart';
import 'package:flutter_test_logger/features/supplements/models/slang_entry.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class SlangPage extends StatefulWidget {
  const SlangPage({super.key, required this.store});

  final SupplementsStore store;

  @override
  State<SlangPage> createState() => _SlangPageState();
}

class _SlangPageState extends State<SlangPage> {
  final TextEditingController _probe = TextEditingController();

  SupplementsStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    _probe.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _probe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final grey = TextStyle(color: Colors.grey.shade600);
        final supplementSlang = [
          for (final e in _store.slang)
            if (e.kind == SlangKind.supplement) e,
        ];
        final intakeSlang = [
          for (final e in _store.slang)
            if (e.kind == SlangKind.intake) e,
        ];
        final notIntakeSlang = [
          for (final e in _store.slang)
            if (e.kind == SlangKind.notIntake) e,
        ];
        return Scaffold(
          appBar: AppBar(title: Text(l10n.slangTitle)),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(l10n.slangIntro, style: grey),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  key: const Key('slang_probe'),
                  controller: _probe,
                  decoration: InputDecoration(
                    labelText: l10n.slangProbe,
                    hintText: l10n.slangProbeHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              if (_probe.text.trim().isNotEmpty) _probeResult(l10n),
              _header(l10n.slangSupplements),
              if (supplementSlang.isEmpty)
                _empty(l10n.slangSupplementsEmpty, grey),
              for (final e in supplementSlang) _tile(l10n, e),
              _header(l10n.slangIntakeWords),
              for (final e in intakeSlang) _tile(l10n, e),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(
                  l10n.slangBuiltIn(intakeWords.join(', ')),
                  key: const Key('slang_builtin'),
                  style: grey,
                ),
              ),
              _header(l10n.slangNotIntakeWords),
              for (final e in notIntakeSlang) _tile(l10n, e),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(
                  '${l10n.slangNotIntakeNote}\n'
                  '${l10n.slangBuiltIn(notIntakeWords.join(', '))}',
                  key: const Key('slang_builtin_not_intake'),
                  style: grey,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            key: const Key('slang_add'),
            heroTag: null,
            tooltip: l10n.slangAdd,
            onPressed: () => _edit(context),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  /// Что найдётся в записи с текстом из «Проверить фразу».
  Widget _probeResult(AppLocalizations l10n) {
    final note = Note(text: _probe.text, createdAt: DateTime.now());
    final found = IntakeMatcher(
      _store.supplements,
      slang: _store.slang,
    ).find(note);
    final text = found.isEmpty
        ? l10n.slangProbeNothing
        : l10n.slangProbeFound(
            found
                .map((i) {
                  final dose = i.amount == null
                      ? ''
                      : ' ${formatDose(i.amount!)} ${i.unit}'.trimRight();
                  return '${i.supplement.name}$dose';
                })
                .join(', '),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Text(
        text,
        key: const Key('slang_probe_result'),
        style: TextStyle(
          color: found.isEmpty
              ? Colors.grey.shade600
              : Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _header(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
  );

  Widget _empty(String text, TextStyle style) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Text(text, style: style),
  );

  Widget _tile(AppLocalizations l10n, SlangEntry e) {
    final supplement = e.supplementId == null
        ? null
        : _store.byId(e.supplementId!);
    return ListTile(
      key: Key('slang_${e.phrase}'),
      leading: Icon(switch (e.kind) {
        SlangKind.intake => Icons.bolt,
        SlangKind.notIntake => Icons.block,
        SlangKind.supplement => Icons.short_text,
      }),
      title: Text(e.phrase),
      subtitle: switch (e.kind) {
        SlangKind.intake || SlangKind.notIntake => null,
        SlangKind.supplement => Text(
          [
            '→ ${supplement?.name ?? '?'}',
            if (isShortSlang(e.phrase)) l10n.slangShortNote,
          ].join(' · '),
        ),
      },
      onTap: () => _edit(context, e),
      trailing: IconButton(
        key: Key('slang_delete_${e.phrase}'),
        icon: const Icon(Icons.delete_outline),
        tooltip: l10n.delete,
        onPressed: () => _store.deleteSlang(e.id),
      ),
    );
  }

  /// Новое слово или правка: что пишется, что значит.
  Future<void> _edit(BuildContext context, [SlangEntry? entry]) async {
    final l10n = AppLocalizations.of(context)!;
    final supplements = [..._store.supplements]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final phrase = TextEditingController(text: entry?.phrase ?? '');
    var kind = entry?.kind ?? SlangKind.supplement;
    String? supplementId = entry?.supplementId ?? supplements.firstOrNull?.id;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setState) {
          final canSave =
              phrase.text.trim().isNotEmpty &&
              (kind == SlangKind.intake || supplementId != null);
          return AlertDialog(
            title: Text(entry == null ? l10n.slangAdd : l10n.slangEdit),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<SlangKind>(
                    segments: [
                      ButtonSegment(
                        value: SlangKind.supplement,
                        label: Text(
                          l10n.slangKindSupplement,
                          key: const Key('slang_kind_supplement'),
                        ),
                      ),
                      ButtonSegment(
                        value: SlangKind.notIntake,
                        label: Text(
                          l10n.slangKindNotIntake,
                          key: const Key('slang_kind_not_intake'),
                        ),
                      ),
                      ButtonSegment(
                        value: SlangKind.intake,
                        label: Text(
                          l10n.slangKindIntake,
                          key: const Key('slang_kind_intake'),
                        ),
                      ),
                    ],
                    selected: {kind},
                    onSelectionChanged: (v) => setState(() => kind = v.first),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('slang_phrase'),
                    controller: phrase,
                    autofocus: entry == null,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.slangPhrase,
                      hintText: switch (kind) {
                        SlangKind.intake => l10n.slangPhraseIntakeHint,
                        SlangKind.notIntake => l10n.slangPhraseNotIntakeHint,
                        SlangKind.supplement => l10n.slangPhraseSupplementHint,
                      },
                    ),
                  ),
                  if (kind == SlangKind.supplement) ...[
                    const SizedBox(height: 12),
                    if (supplements.isEmpty)
                      Text(
                        l10n.slangNoSupplements,
                        style: TextStyle(color: Colors.grey.shade600),
                      )
                    else
                      DropdownButtonFormField<String>(
                        key: const Key('slang_supplement'),
                        initialValue: supplementId,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: l10n.slangMeans),
                        items: [
                          for (final s in supplements)
                            DropdownMenuItem(
                              key: Key('slang_supplement_${s.name}'),
                              value: s.id,
                              child: Text(s.name),
                            ),
                        ],
                        onChanged: (v) => setState(() => supplementId = v),
                      ),
                    if (isShortSlang(phrase.text) &&
                        phrase.text.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.slangShortHint,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                key: const Key('slang_save'),
                onPressed: canSave ? () => Navigator.pop(dialog, true) : null,
                child: Text(l10n.save),
              ),
            ],
          );
        },
      ),
    );
    if (ok != true) return;
    final text = phrase.text.trim();
    if (entry == null) {
      await _store.addSlang(
        phrase: text,
        kind: kind,
        supplementId: supplementId,
      );
    } else {
      await _store.updateSlang(
        entry.copyWith(
          phrase: text,
          kind: kind,
          supplementId: () =>
              kind == SlangKind.supplement ? supplementId : null,
        ),
      );
    }
  }
}
