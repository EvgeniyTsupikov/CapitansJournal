// lib/features/supplements/ui/supplements_view.dart
//
// Архив → «БАДы»: справочник по категориям. У вещества — доза по
// умолчанию, сколько раз принималось и когда последний раз (приёмы
// находятся в тексте записей, см. intake_matcher.dart). Категории и
// вещества добавляются, переименовываются и удаляются вручную; записи при
// этом не меняются. Нажатие на вещество — окно с приёмами (см.
// supplement_details.dart), долгое нажатие — правка.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/core/utils/date_format.dart';
import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/notes/ui/day_section.dart';
import 'package:flutter_test_logger/features/supplements/data/intake_matcher.dart';
import 'package:flutter_test_logger/features/supplements/data/supplements_store.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';
import 'package:flutter_test_logger/features/supplements/ui/supplement_details.dart';
import 'package:flutter_test_logger/features/supplements/ui/slang_page.dart';
import 'package:flutter_test_logger/features/supplements/ui/supplement_dialogs.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

enum _CategoryAction { addSupplement, rename, reorder, delete }

class SupplementsView extends StatelessWidget {
  const SupplementsView({
    super.key,
    required this.store,
    required this.notes,
    this.actions,
  });

  final SupplementsStore store;
  final List<Note> notes;

  /// Действия с записью — в окне записи из списка приёмов.
  final NoteActions? actions;

  /// Окно вещества; «Настройки» в нём — правка.
  Future<void> _showDetails(
    BuildContext context,
    Supplement supplement,
    List<Intake> intakes,
  ) async {
    final category = store.categories
        .where((c) => c.id == supplement.categoryId)
        .firstOrNull;
    final edit = await showSupplementDetails(
      context,
      store: store,
      supplement: supplement,
      categoryName: category?.name,
      intakes: intakes,
      actions: actions,
    );
    if (edit && context.mounted) await _editSupplement(context, supplement);
  }

  Future<void> _addCategory(BuildContext context) async {
    final name = await showCategoryNameDialog(context);
    if (name != null) await store.addCategory(name);
  }

  Future<void> _addSupplement(
    BuildContext context,
    SupplementCategory category,
  ) async {
    final result = await showSupplementDialog(
      context,
      categories: store.categories,
      categoryId: category.id,
    );
    if (result case SupplementSaved(
      :final categoryId,
      :final name,
      :final aliases,
      :final dose,
      :final unit,
    )) {
      await store.addSupplement(
        categoryId: categoryId,
        name: name,
        aliases: aliases,
        dose: dose,
        unit: unit,
      );
    }
  }

  Future<void> _editSupplement(
    BuildContext context,
    Supplement supplement,
  ) async {
    final result = await showSupplementDialog(
      context,
      categories: store.categories,
      categoryId: supplement.categoryId,
      supplement: supplement,
    );
    switch (result) {
      case SupplementSaved(
        :final categoryId,
        :final name,
        :final aliases,
        :final dose,
        :final unit,
      ):
        await store.updateSupplement(
          Supplement(
            id: supplement.id,
            categoryId: categoryId,
            name: name,
            aliases: aliases,
            dose: dose,
            unit: unit,
            notIntakes: supplement.notIntakes,
          ),
        );
      case SupplementDeleted():
        if (!context.mounted) return;
        final l10n = AppLocalizations.of(context)!;
        final ok = await _confirm(
          context,
          l10n.supplementDeleteConfirm(supplement.name),
        );
        if (ok) await store.deleteSupplement(supplement);
      case null:
        break;
    }
  }

  Future<void> _categoryAction(
    BuildContext context,
    SupplementCategory category,
    _CategoryAction action,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    switch (action) {
      case _CategoryAction.addSupplement:
        await _addSupplement(context, category);
      case _CategoryAction.rename:
        final name = await showCategoryNameDialog(
          context,
          initial: category.name,
        );
        if (name != null) await store.renameCategory(category, name);
      case _CategoryAction.reorder:
        final order = await showCategoryOrderDialog(context, store.categories);
        if (order != null) await store.reorderCategories(order);
      case _CategoryAction.delete:
        final count = store.inCategory(category.id).length;
        final ok = await _confirm(
          context,
          l10n.supplementCategoryDeleteConfirm(category.name, count),
        );
        if (ok) await store.deleteCategory(category);
    }
  }

  Future<bool> _confirm(BuildContext context, String text) async {
    final l10n = AppLocalizations.of(context)!;
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            content: Text(text),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                key: const Key('supplement_confirm_delete'),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.delete),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final grey = TextStyle(color: Colors.grey.shade600);
    final intakes = IntakeMatcher(
      store.supplements,
      slang: store.slang,
    ).bySupplement(notes);
    final addCategory = Padding(
      padding: const EdgeInsets.all(16),
      child: OutlinedButton.icon(
        key: const Key('supplement_add_category'),
        onPressed: () => _addCategory(context),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: Text(l10n.supplementCategoryNew),
      ),
    );
    if (store.categories.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.supplementsEmpty, style: grey),
          addCategory,
        ],
      );
    }
    return ListView(
      children: [
        ListTile(
          key: const Key('supplement_slang'),
          leading: const Icon(Icons.translate),
          title: Text(l10n.slangTitle),
          subtitle: Text(
            store.slang.isEmpty
                ? l10n.slangTileHint
                : store.slang.map((e) => e.phrase).join(', '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => SlangPage(store: store)),
          ),
        ),
        for (final category in store.categories)
          ExpansionTile(
            key: PageStorageKey('supplement_category_${category.id}'),
            initiallyExpanded: true,
            title: Text(category.name),
            trailing: PopupMenuButton<_CategoryAction>(
              key: Key('supplement_category_menu_${category.name}'),
              onSelected: (a) => _categoryAction(context, category, a),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _CategoryAction.addSupplement,
                  child: Text(l10n.supplementNew),
                ),
                PopupMenuItem(
                  value: _CategoryAction.rename,
                  child: Text(l10n.supplementCategoryRename),
                ),
                if (store.categories.length > 1)
                  PopupMenuItem(
                    key: const Key('supplement_category_reorder'),
                    value: _CategoryAction.reorder,
                    child: Text(l10n.supplementCategoryOrder),
                  ),
                PopupMenuItem(
                  value: _CategoryAction.delete,
                  child: Text(l10n.delete),
                ),
              ],
            ),
            children: [
              for (final s in store.inCategory(category.id))
                ListTile(
                  key: Key('supplement_${s.name}'),
                  contentPadding: const EdgeInsets.only(left: 32, right: 16),
                  leading: const Icon(Icons.medication_outlined),
                  title: Text(s.name),
                  subtitle: Text(_subtitle(l10n, s, intakes[s.id])),
                  onTap: () => _showDetails(context, s, intakes[s.id] ?? []),
                  onLongPress: () => _editSupplement(context, s),
                ),
              ListTile(
                key: Key('supplement_add_${category.name}'),
                contentPadding: const EdgeInsets.only(left: 32, right: 16),
                leading: const Icon(Icons.add),
                title: Text(l10n.supplementNew, style: grey),
                onTap: () => _addSupplement(context, category),
              ),
            ],
          ),
        addCategory,
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(l10n.supplementsHint, style: grey),
        ),
      ],
    );
  }

  /// «400 мг · 12 приёмов · последний 2026-12-05».
  String _subtitle(AppLocalizations l10n, Supplement s, List<Intake>? all) {
    final intakes = all == null ? null : countedIntakes(all);
    final parts = <String>[
      if (s.dose != null) '${formatDose(s.dose!)} ${s.unit}'.trim(),
      if (intakes == null || intakes.isEmpty)
        l10n.supplementNoIntakes
      else ...[
        l10n.supplementIntakes(intakes.length),
        l10n.supplementLast(formatDate(intakes.first.at)),
      ],
    ];
    return parts.join(' · ');
  }
}
