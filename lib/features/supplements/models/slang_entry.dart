// lib/features/supplements/models/slang_entry.dart
//
// Словарь сленга (Архив → «БАДы» → «Словарь сленга»): свои слова,
// чтобы приёмы находились в записях вроде «зарядил н, м, х».
//   - [SlangKind.supplement] — сокращение или сленг вещества: «м» →
//     Магний, «магнюха» → Магний. Короткое (1–2 знака) считается, только
//     если во фразе есть слово приёма — иначе «в 5 м от дома» стало бы
//     приёмом магния.
//   - [SlangKind.intake] — слово приёма: «зарядил», «закинул».

enum SlangKind { supplement, intake, notIntake }

class SlangEntry {
  const SlangEntry({
    required this.id,
    required this.phrase,
    required this.kind,
    this.supplementId,
  });

  final String id;

  /// Слово или сокращение, как пишется в записях.
  final String phrase;
  final SlangKind kind;

  /// Вещество из справочника (у [SlangKind.supplement]).
  final String? supplementId;

  Map<String, dynamic> toJson() => {
    'id': id,
    'phrase': phrase,
    'kind': kind.name,
    if (supplementId != null) 'supplementId': supplementId,
  };

  factory SlangEntry.fromJson(Map<String, dynamic> json) => SlangEntry(
    id: json['id'] as String,
    phrase: json['phrase'] as String? ?? '',
    kind: SlangKind.values.firstWhere(
      (k) => k.name == json['kind'],
      orElse: () => SlangKind.supplement,
    ),
    supplementId: json['supplementId'] as String?,
  );

  SlangEntry copyWith({
    String? phrase,
    SlangKind? kind,
    String? Function()? supplementId,
  }) => SlangEntry(
    id: id,
    phrase: phrase ?? this.phrase,
    kind: kind ?? this.kind,
    supplementId: supplementId == null ? this.supplementId : supplementId(),
  );
}
