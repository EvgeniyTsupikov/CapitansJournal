// lib/features/supplements/models/supplement.dart
//
// Справочник БАДов: категории («Минералы», «Аминокислоты») и вещества
// («Магний», «L-теанин», «Глицин»). У вещества — другие названия, по
// которым оно узнаётся в тексте записей («л-теанин», «теанин»), и доза по
// умолчанию с единицей (400 мг, 1 шт) — для кнопки «Принял БАД» и для
// записей без дозы.

class SupplementCategory {
  SupplementCategory({required this.id, required this.name});

  final String id;
  String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory SupplementCategory.fromJson(Map<String, dynamic> json) =>
      SupplementCategory(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
      );
}

class Supplement {
  Supplement({
    required this.id,
    required this.categoryId,
    required this.name,
    this.aliases = const [],
    this.dose,
    this.unit = '',
  });

  final String id;
  String categoryId;
  String name;

  /// Другие названия для поиска в записях.
  List<String> aliases;

  /// Доза по умолчанию (null — не задана).
  double? dose;

  /// Единица: мг, г, мкг, мл, шт, капс, МЕ…
  String unit;

  /// Название и другие названия — всё, по чему вещество узнаётся.
  List<String> get names => [
    name,
    ...aliases,
  ].map((n) => n.trim()).where((n) => n.isNotEmpty).toList();

  Map<String, dynamic> toJson() => {
    'id': id,
    'categoryId': categoryId,
    'name': name,
    'aliases': aliases,
    'dose': dose,
    'unit': unit,
  };

  factory Supplement.fromJson(Map<String, dynamic> json) => Supplement(
    id: json['id'] as String,
    categoryId: json['categoryId'] as String? ?? '',
    name: json['name'] as String? ?? '',
    aliases: [
      for (final a in (json['aliases'] as List? ?? const []))
        if (a is String) a,
    ],
    dose: (json['dose'] as num?)?.toDouble(),
    unit: json['unit'] as String? ?? '',
  );
}

/// «400», «1.5», «0.25» — без лишних нулей.
String formatDose(double dose) {
  if (dose == dose.roundToDouble()) return dose.toInt().toString();
  return dose
      .toStringAsFixed(3)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}
