// lib/features/facts/models/day_fact.dart
//
// Факт о дне — вывод над записями: «где вы были», итог дня своими
// словами (позже — сводки ИИ и др.). Записи остаются как есть, факт лишь ссылается на них. У факта
// всегда есть происхождение:
//   - кто сделал: вы, правила приложения или ИИ (и какая версия/модель);
//   - насколько уверен (для правил и ИИ, от 0 до 1);
//   - по каким записям (id записи и найденная фраза);
//   - подтвердили ли вы его и когда.
// Факты не меняются и не удаляются: новое решение — новый факт, который
// ссылается на прежний (`supersedes`). Так видна вся история.

/// Кто сделал вывод.
enum FactSource { user, rules, ai }

/// Состояние факта.
enum FactStatus {
  /// Предложен правилами или ИИ, вы ещё не решили.
  suggested,

  /// Принят как есть (или задан вами).
  confirmed,

  /// Принят с вашей правкой.
  edited,

  /// Отклонён (скрыт).
  rejected,
}

/// Виды фактов.
abstract final class FactKind {
  /// Локация дня; значение — [FactLocation.toJson].
  static const String location = 'location';

  /// Итог дня, который пишете вы; значение — `{'text': …}` (пустой текст —
  /// итог стёрт).
  static const String summary = 'summary';

  /// Итоги недели, месяца и года; факт — о первом дне периода
  /// (см. summary_period.dart), значение — как у итога дня.
  static const String weekSummary = 'summary_week';
  static const String monthSummary = 'summary_month';
  static const String yearSummary = 'summary_year';
}

/// Основание: запись и фраза из неё, по которой сделан вывод.
class FactEvidence {
  const FactEvidence(this.noteId, [this.quote]);

  final String noteId;
  final String? quote;

  Map<String, Object?> toJson() =>
      {'note_id': noteId, if (quote != null) 'quote': quote};

  factory FactEvidence.fromJson(Map<String, Object?> json) =>
      FactEvidence(json['note_id'] as String, json['quote'] as String?);
}

class DayFact {
  DayFact({
    required this.id,
    required this.day,
    required this.kind,
    required this.value,
    required this.source,
    required this.status,
    required this.createdAt,
    this.sourceDetail,
    this.confidence,
    this.evidence = const [],
    this.decidedAt,
    this.supersedes,
  });

  final String id;

  /// День `yyyy-MM-dd` (местное время записей).
  final String day;

  /// [FactKind].
  final String kind;

  /// Значение (JSON), формат зависит от вида.
  final Map<String, Object?> value;

  final FactSource source;

  /// Версия правил или название модели ИИ: «Правила v1», «Gemma 3n E2B».
  final String? sourceDetail;

  /// Уверенность правил или ИИ, от 0 до 1. У ваших фактов — null.
  final double? confidence;

  final List<FactEvidence> evidence;
  final FactStatus status;

  /// Когда сделан вывод (UTC).
  final DateTime createdAt;

  /// Когда вы приняли или отклонили его (UTC).
  final DateTime? decidedAt;

  /// id факта, который этот заменил.
  final String? supersedes;

  /// Принят: задан вами, подтверждён или исправлен.
  bool get isAccepted =>
      status == FactStatus.confirmed || status == FactStatus.edited;

  Map<String, Object?> toJson() => {
        'id': id,
        'day': day,
        'kind': kind,
        'value': value,
        'source': source.name,
        'source_detail': sourceDetail,
        'confidence': confidence,
        'evidence': [for (final e in evidence) e.toJson()],
        'status': status.name,
        'created_at_utc': createdAt.toUtc().millisecondsSinceEpoch,
        'decided_at_utc': decidedAt?.toUtc().millisecondsSinceEpoch,
        'supersedes': supersedes,
      };

  factory DayFact.fromJson(Map<String, Object?> json) {
    DateTime? time(Object? ms) => ms == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch((ms as num).toInt(), isUtc: true);
    return DayFact(
      id: json['id'] as String,
      day: json['day'] as String,
      kind: json['kind'] as String,
      value: Map<String, Object?>.from(json['value'] as Map),
      source: FactSource.values.byName(json['source'] as String),
      sourceDetail: json['source_detail'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
      evidence: [
        for (final e in (json['evidence'] as List? ?? const []))
          FactEvidence.fromJson(Map<String, Object?>.from(e as Map)),
      ],
      status: FactStatus.values.byName(json['status'] as String),
      createdAt: time(json['created_at_utc'])!,
      decidedAt: time(json['decided_at_utc']),
      supersedes: json['supersedes'] as String?,
    );
  }
}

/// Город в значении локации.
class LocationPlace {
  const LocationPlace(this.id, this.name, this.country);

  /// id GeoNames.
  final int id;
  final String name;

  /// Код страны (ISO 3166-1).
  final String country;

  Map<String, Object?> toJson() =>
      {'id': id, 'name': name, 'country': country};

  factory LocationPlace.fromJson(Map<String, Object?> json) => LocationPlace(
        (json['id'] as num).toInt(),
        json['name'] as String,
        json['country'] as String,
      );
}

/// Значение факта-локации: текст для показа и, если известны, города
/// маршрута по порядку.
class FactLocation {
  const FactLocation(this.text, [this.places = const []]);

  final String text;
  final List<LocationPlace> places;

  /// id городов через «>» — по ней видно, что маршрут тот же.
  String get signature => places.map((p) => p.id).join('>');

  Map<String, Object?> toJson() => {
        'text': text,
        if (places.isNotEmpty) 'places': [for (final p in places) p.toJson()],
      };

  factory FactLocation.fromJson(Map<String, Object?> json) => FactLocation(
        json['text'] as String? ?? '',
        [
          for (final p in (json['places'] as List? ?? const []))
            LocationPlace.fromJson(Map<String, Object?>.from(p as Map)),
        ],
      );
}
