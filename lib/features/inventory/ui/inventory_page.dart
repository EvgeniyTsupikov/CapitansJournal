// lib/features/inventory/ui/inventory_page.dart
//
// Вкладка «Вещи»: поиск, список вещей (номер, название, бренд, размер,
// цвет), «+» — новая вещь; нажатие открывает карточку-редактор.

import 'package:material_ui/material_ui.dart';

import 'package:flutter_test_logger/features/inventory/data/inventory_store.dart';
import 'package:flutter_test_logger/features/inventory/models/inventory_item.dart';
import 'package:flutter_test_logger/features/inventory/ui/inventory_edit_page.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key, required this.store});

  final InventoryStore store;

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  String _query = '';

  Future<void> _open(InventoryItem? item) async {
    final result = await Navigator.of(context).push<InventoryItem>(
      MaterialPageRoute(
        builder: (_) => InventoryEditPage(item: item, store: widget.store),
      ),
    );
    if (result == null) return;
    if (item == null) {
      widget.store.add(result);
    } else {
      widget.store.update(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final list = widget.store.search(_query);
        return Scaffold(
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  key: const Key('inventory_search'),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.inventorySearchHint,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.inventoryEmpty,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ),
                      )
                    : ListView(
                        children: [
                          for (final e in list)
                            ListTile(
                              key: Key('inventory_${e.id}'),
                              leading: Text(
                                e.code,
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                              title: Text(
                                e.name.isEmpty ? l10n.untitled : e.name,
                              ),
                              subtitle: Text(
                                [
                                  e.brand,
                                  e.size,
                                  e.color,
                                ].where((s) => s.isNotEmpty).join(' · '),
                              ),
                              onTap: () => _open(e),
                            ),
                        ],
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            key: const Key('inventory_add'),
            heroTag: null,
            tooltip: l10n.inventoryNew,
            onPressed: () => _open(null),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
