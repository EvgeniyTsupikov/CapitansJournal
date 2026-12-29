// «Инвентарь»: модель, номера I-n, поиск, экран и восстановление из копии.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/core/storage/json_list_store.dart';
import 'package:flutter_test_logger/features/export/data/backup_restore.dart';
import 'package:flutter_test_logger/features/export/data/data_category.dart';
import 'package:flutter_test_logger/features/inventory/data/inventory_store.dart';
import 'package:flutter_test_logger/features/inventory/models/inventory_item.dart';
import 'package:flutter_test_logger/features/inventory/ui/inventory_page.dart';

import '../../helpers/in_memory_notes.dart';
import '../../helpers/localized_app.dart';

InventoryStore _store() => InventoryStore(
  storage: JsonListStore<InventoryItem>(
    key: 'test_inventory',
    fromJson: InventoryItem.fromJson,
    toJson: (i) => i.toJson(),
  ),
);

InventoryItem _draft(String name, {String brand = '', List<String>? links}) =>
    InventoryItem(
      id: '',
      name: name,
      brand: brand,
      links: links ?? const [],
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  useInMemoryNotes();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('JSON: пустые поля не пишутся, ссылки и теги читаются', () {
    final item = InventoryItem(
      id: 'a',
      number: 7,
      name: 'Куртка',
      brand: 'North',
      tags: const ['зима'],
      links: const ['https://a.example', 'b.example'],
      createdAt: DateTime(2026, 1, 1),
    );
    expect(item.code, 'I-7');
    expect(InventoryItem.fromJson(item.toJson()).links, item.links);
    expect(InventoryItem.fromJson(item.toJson()).tags, ['зима']);
    expect(item.toJson().containsKey('size'), isFalse);
  });

  test('номера I-n растут и не меняются при правке', () async {
    final store = _store();
    final a = store.add(_draft('Куртка'));
    final b = store.add(_draft('Ботинки'));
    expect([a.code, b.code], ['I-1', 'I-2']);
    store.update(b.copyWith(name: 'Ботинки зимние', number: 99));
    expect(store.byId(b.id)!.code, 'I-2');
    store.delete(a.id);
    expect(store.add(_draft('Шапка')).code, 'I-3');
    await store.flush();
  });

  test('поиск по названию, бренду, коду и ссылке', () async {
    final store = _store();
    store.add(_draft('Куртка', brand: 'North'));
    store.add(_draft('Ботинки', links: ['https://shop.example/x']));
    expect(store.search('north').single.name, 'Куртка');
    expect(store.search('I-2').single.name, 'Ботинки');
    expect(store.search('shop.example').single.name, 'Ботинки');
    expect(store.search('').length, 2);
    await store.flush();
  });

  testWidgets('экран: добавить вещь, найти, открыть и удалить', (tester) async {
    final store = _store();
    await tester.pumpWidget(localizedApp(InventoryPage(store: store)));
    await tester.tap(find.byKey(const Key('inventory_add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('inventory_name')), 'Куртка');
    await tester.enterText(find.byKey(const Key('inventory_brand')), 'North');
    await tester.enterText(
      find.byKey(const Key('inventory_link_field')),
      'https://shop.example',
    );
    await tester.tap(find.byKey(const Key('inventory_save')));
    await tester.pumpAndSettle();
    final item = store.items.single;
    expect(item.code, 'I-1');
    expect(item.links, ['https://shop.example']);
    expect(find.text('Куртка'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('inventory_search')), 'нет');
    await tester.pump();
    expect(find.text('Куртка'), findsNothing);
    await tester.enterText(find.byKey(const Key('inventory_search')), 'north');
    await tester.pump();
    await tester.tap(find.byKey(Key('inventory_${item.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('inventory_delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('inventory_delete_confirm')));
    await tester.pumpAndSettle();
    expect(store.items, isEmpty);
    await tester.runAsync(store.flush);
  });

  test('восстановление из копии: вещи добавляются по id', () async {
    final backup = BackupContents(
      data: {
        'inventory_json': [
          InventoryItem(
            id: 'i1',
            number: 4,
            name: 'Рюкзак',
            createdAt: DateTime(2026, 1, 1),
          ).toJson(),
        ],
      },
    );
    expect(categoryOfBackupKey('inventory_json'), DataCategory.inventory);
    final plan = await RestorePlan.build(backup, currentNotes: const []);
    expect(plan.toAdd[RestoreSection.inventory], 1);
  });
}
