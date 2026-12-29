// lib/features/inventory/models/inventory_item.dart
//
// Вещь из «Инвентаря»: название, бренд, номер (I-7, выдаёт хранилище),
// размер, цвет, заметки, теги и несколько ссылок на покупку.

class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.name,
    this.number,
    this.brand = '',
    this.size = '',
    this.color = '',
    this.notes = '',
    this.tags = const [],
    this.links = const [],
    required this.createdAt,
    this.updatedAt,
  });

  final String id;

  /// Сквозной номер (I-7); выдаёт `InventoryStore`.
  final int? number;
  final String name;
  final String brand;
  final String size;
  final String color;
  final String notes;
  final List<String> tags;

  /// Где купить / где куплено.
  final List<String> links;
  final DateTime createdAt;
  final DateTime? updatedAt;

  String get code => number == null ? '' : 'I-$number';

  Map<String, dynamic> toJson() => {
    'id': id,
    if (number != null) 'number': number,
    'name': name,
    if (brand.isNotEmpty) 'brand': brand,
    if (size.isNotEmpty) 'size': size,
    if (color.isNotEmpty) 'color': color,
    if (notes.isNotEmpty) 'notes': notes,
    if (tags.isNotEmpty) 'tags': tags,
    if (links.isNotEmpty) 'links': links,
    'createdAt': createdAt.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };

  static List<String> _strings(Object? v) => [
    for (final s in v as List<dynamic>? ?? const [])
      if (s is String) s,
  ];

  factory InventoryItem.fromJson(Map<String, dynamic> json) => InventoryItem(
    id: json['id'] as String,
    number: (json['number'] as num?)?.toInt(),
    name: json['name'] as String? ?? '',
    brand: json['brand'] as String? ?? '',
    size: json['size'] as String? ?? '',
    color: json['color'] as String? ?? '',
    notes: json['notes'] as String? ?? '',
    tags: _strings(json['tags']),
    links: _strings(json['links']),
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
    updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
  );

  InventoryItem copyWith({
    int? number,
    String? name,
    String? brand,
    String? size,
    String? color,
    String? notes,
    List<String>? tags,
    List<String>? links,
    DateTime? updatedAt,
  }) => InventoryItem(
    id: id,
    number: number ?? this.number,
    name: name ?? this.name,
    brand: brand ?? this.brand,
    size: size ?? this.size,
    color: color ?? this.color,
    notes: notes ?? this.notes,
    tags: tags ?? this.tags,
    links: links ?? this.links,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  /// Подходит ли вещь под поисковый запрос (по всем текстовым полям и коду).
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [
      name,
      brand,
      size,
      color,
      notes,
      code,
      ...tags,
      ...links,
    ].any((s) => s.toLowerCase().contains(q));
  }
}
