// lib/features/inventory/ui/inventory_edit_page.dart
//
// Карточка вещи: название, бренд, размер, цвет, заметки, теги (через
// запятую) и список ссылок на покупку (нажатие открывает ссылку).
// «Сохранить» возвращает вещь; удаление — в меню с подтверждением.

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter_test_logger/features/inventory/data/inventory_store.dart';
import 'package:flutter_test_logger/features/inventory/models/inventory_item.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class InventoryEditPage extends StatefulWidget {
  const InventoryEditPage({super.key, this.item, required this.store});

  /// null — новая вещь.
  final InventoryItem? item;
  final InventoryStore store;

  @override
  State<InventoryEditPage> createState() => _InventoryEditPageState();
}

class _InventoryEditPageState extends State<InventoryEditPage> {
  late final _name = TextEditingController(text: widget.item?.name);
  late final _brand = TextEditingController(text: widget.item?.brand);
  late final _size = TextEditingController(text: widget.item?.size);
  late final _color = TextEditingController(text: widget.item?.color);
  late final _notes = TextEditingController(text: widget.item?.notes);
  late final _tags = TextEditingController(text: widget.item?.tags.join(', '));
  late final List<String> _links = List.of(widget.item?.links ?? const []);
  final _newLink = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _brand, _size, _color, _notes, _tags, _newLink]) {
      c.dispose();
    }
    super.dispose();
  }

  void _addLink() {
    final link = _newLink.text.trim();
    if (link.isEmpty) return;
    setState(() {
      _links.add(link);
      _newLink.clear();
    });
  }

  Future<void> _openLink(String link) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final uri = Uri.tryParse(link.contains('://') ? link : 'https://$link');
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.inventoryLinkError)));
    }
  }

  void _save() {
    if (_newLink.text.trim().isNotEmpty) _addLink();
    final base =
        widget.item ??
        InventoryItem(id: '', name: '', createdAt: DateTime.now());
    Navigator.pop(
      context,
      base.copyWith(
        name: _name.text.trim(),
        brand: _brand.text.trim(),
        size: _size.text.trim(),
        color: _color.text.trim(),
        notes: _notes.text.trim(),
        tags: [
          for (final t in _tags.text.split(','))
            if (t.trim().isNotEmpty) t.trim(),
        ],
        links: _links,
      ),
    );
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.inventoryDeleteTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('inventory_delete_confirm'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    widget.store.delete(widget.item!.id);
    Navigator.pop(context);
  }

  Widget _field(
    String key,
    TextEditingController c,
    String label, {
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      key: Key(key),
      controller: c,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(
        title: Text(item == null ? l10n.inventoryNew : item.code),
        actions: [
          if (item != null)
            IconButton(
              key: const Key('inventory_delete'),
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          TextButton(
            key: const Key('inventory_save'),
            onPressed: _save,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _field('inventory_name', _name, l10n.inventoryName),
          _field('inventory_brand', _brand, l10n.inventoryBrand),
          _field('inventory_size', _size, l10n.inventorySize),
          _field('inventory_color', _color, l10n.inventoryColor),
          _field('inventory_tags', _tags, l10n.inventoryTags),
          _field('inventory_notes', _notes, l10n.inventoryNotes, maxLines: 4),
          Text(
            l10n.inventoryLinks,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          for (final link in _links)
            ListTile(
              key: Key('inventory_link_$link'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.link),
              title: Text(link, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => _openLink(link),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.delete,
                onPressed: () => setState(() => _links.remove(link)),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('inventory_link_field'),
                  controller: _newLink,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(hintText: l10n.inventoryLinkHint),
                  onSubmitted: (_) => _addLink(),
                ),
              ),
              IconButton(
                key: const Key('inventory_link_add'),
                icon: const Icon(Icons.add),
                onPressed: _addLink,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
