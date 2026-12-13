// lib/features/routines/ui/complexes_page.dart
//
// «Комплексы»: наборы рутин по порядку («Утренняя рутина»). Список
// перетаскивается; нажатие — правка: название, рутины (перетаскивание,
// убрать), «Добавить рутины» — из библиотеки.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/routines/data/routines_store.dart';
import 'package:flutter_test_logger/features/routines/models/routine.dart';
import 'package:flutter_test_logger/features/routines/ui/routine_dialogs.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class ComplexesPage extends StatelessWidget {
  const ComplexesPage({super.key, required this.store});

  final RoutinesStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.complexes)),
        body: store.complexes.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.complexesEmpty,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              )
            : ReorderableListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: store.complexes.length,
                onReorderItem: store.moveComplex,
                itemBuilder: (context, i) {
                  final c = store.complexes[i];
                  final routines = store.routinesOf(c);
                  return ListTile(
                    key: ValueKey(c.id),
                    leading: const Icon(Icons.playlist_play),
                    title: Text(c.name),
                    subtitle: Text(
                      routines.isEmpty
                          ? l10n.complexNoRoutines
                          : routines.map((r) => r.title).join(' → '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => _open(context, c),
                    trailing: PopupMenuButton<String>(
                      key: Key('complex_menu_${c.name}'),
                      onSelected: (v) async {
                        if (v == 'delete' &&
                            await confirmDelete(
                              context,
                              title: l10n.complexDeleteTitle,
                            )) {
                          store.deleteComplex(c.id);
                        } else if (v == 'edit' && context.mounted) {
                          await _open(context, c);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(l10n.delete),
                        ),
                      ],
                    ),
                  );
                },
              ),
        floatingActionButton: FloatingActionButton(
          key: const Key('complex_add'),
          heroTag: null,
          tooltip: l10n.complexNew,
          onPressed: () => _open(context, null),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, RoutineComplex? complex) =>
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ComplexEditPage(store: store, complex: complex),
        ),
      );
}

/// Правка комплекса; [complex] == null — новый.
class ComplexEditPage extends StatefulWidget {
  const ComplexEditPage({super.key, required this.store, this.complex});

  final RoutinesStore store;
  final RoutineComplex? complex;

  @override
  State<ComplexEditPage> createState() => _ComplexEditPageState();
}

class _ComplexEditPageState extends State<ComplexEditPage> {
  late final TextEditingController _name =
      TextEditingController(text: widget.complex?.name ?? '');
  late final List<Routine> _routines =
      widget.complex == null ? [] : widget.store.routinesOf(widget.complex!);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _addRoutines() async {
    final picked = await pickRoutines(context, widget.store);
    if (picked == null) return;
    setState(() => _routines.addAll(picked));
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final name = _name.text.trim().isEmpty ? l10n.untitled : _name.text.trim();
    final ids = [for (final r in _routines) r.id];
    final complex = widget.complex;
    if (complex == null) {
      widget.store.addComplex(name, ids);
    } else {
      widget.store.updateComplex(complex.copyWith(name: name, routineIds: ids));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.complex == null ? l10n.complexNew : l10n.complexEdit),
        actions: [
          TextButton.icon(
            key: const Key('complex_save'),
            icon: const Icon(Icons.check),
            label: Text(l10n.save),
            onPressed: _save,
          ),
        ],
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        header: Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            key: const Key('complex_name'),
            controller: _name,
            autofocus: widget.complex == null,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.complexName,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        itemCount: _routines.length,
        onReorderItem: (from, to) =>
            setState(() => _routines.insert(to, _routines.removeAt(from))),
        itemBuilder: (context, i) {
          final r = _routines[i];
          return ListTile(
            // Одна рутина может стоять в комплексе дважды — ключ по месту.
            key: ValueKey('${r.id}#$i'),
            leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
            title: Text(r.title),
            subtitle: r.steps.isEmpty
                ? null
                : Text(
                    routineStepsLine(r),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            trailing: IconButton(
              key: Key('complex_remove_$i'),
              icon: const Icon(Icons.close),
              tooltip: l10n.delete,
              onPressed: () => setState(() => _routines.removeAt(i)),
            ),
          );
        },
        footer: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_routines.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    l10n.complexNoRoutines,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
              OutlinedButton.icon(
                key: const Key('complex_add_routines'),
                onPressed: _addRoutines,
                icon: const Icon(Icons.add),
                label: Text(l10n.complexAddRoutines),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
