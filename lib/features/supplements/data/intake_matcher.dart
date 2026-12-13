// lib/features/supplements/data/intake_matcher.dart
//
// Приёмы БАДов из текста записей: вещество из справочника упомянуто
// в записи — значит, принято в её время. Приёмы не хранятся отдельно, а
// каждый раз находятся заново: правка записи сразу меняет приём, а новое
// название вещества находит его и в старых записях.
//
// Как узнаётся вещество:
//   - по названию и другим названиям, без учёта регистра и «ё»;
//   - русские окончания: «магний» → «магния», «магнием»; «глицин» →
//     «глицина» (от слова отрезаются гласные и «й/ь» на конце, затем
//     допускается до 3 букв окончания);
//   - «L-теанин», «l теанин», «L теанин» — одно и то же (дефис и пробел);
//   - пересекаются два вещества («Магний» и «Магний B6») — берётся более
//     длинное совпадение;
//   - одно вещество в одной записи — один приём;
//   - словарь сленга ([SlangEntry]): свои названия веществ («магнюха»)
//     и слова приёма («зарядил»). Короткое сокращение (1–2 знака: «м»)
//     считается, только если рядом доза с единицей («м 400 мг»,
//     «2 капс н») или в той же фразе (до «.», «!», «?», «;» или
//     перевода строки) есть слово приёма — встроенное ([intakeWords])
//     или из словаря: «зарядил н, м, х».
// Доза — число сразу после названия («магний 400 мг», «глицин: 2») или
// число с единицей перед ним («2 капсулы глицина»). Время («магний 22:00»)
// дозой не считается. Число без единицы — в единице вещества. Дозы нет —
// доза по умолчанию из справочника (отмечается как «по умолчанию»).
// Упоминание, отмеченное «не приём», находится, но не считается
// ([Intake.counts]).

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/supplements/models/slang_entry.dart';
import 'package:flutter_test_logger/features/supplements/models/supplement.dart';

/// Встроенные слова приёма; свои добавляются в словаре сленга.
const List<String> intakeWords = [
  'принял',
  'выпил',
  'выпью',
  'пью',
  'съел',
  'закинул',
  'зарядил',
  'took',
];

/// Встроенные слова «не приём»: вещество упомянуто, но не принято.
const List<String> notIntakeWords = [
  'кончился',
  'кончилась',
  'кончились',
  'закончился',
  'закончилась',
  'закончились',
  'купил',
  'купила',
  'заказал',
  'заказала',
];

/// Сокращение, которое без слова приёма не считается: 1–2 знака.
bool isShortSlang(String phrase) =>
    phrase.replaceAll(RegExp(r'[\s\-–]'), '').length <= 2;

/// Граница фразы — для слова приёма рядом с сокращением.
final RegExp _sentenceEnd = RegExp(r'\.(?!\d)|[!?;\n]');

/// Один приём вещества.
class Intake {
  const Intake({
    required this.supplement,
    required this.note,
    required this.amount,
    required this.unit,
    required this.fromDefault,
    this.notIntake = false,
  });

  final Supplement supplement;

  /// Отмечено «не приём» («кончился магний») — не считается.
  final bool notIntake;

  bool get counts => !notIntake;

  String get noteKey => intakeNoteKey(note);

  /// Запись, где найден приём; время приёма — её время.
  final Note note;

  DateTime get at => note.createdAt;

  /// Сколько (null — неизвестно: нет ни в записи, ни в справочнике).
  final double? amount;
  final String unit;

  /// Доза взята из справочника, а не из записи.
  final bool fromDefault;
}

/// Ключ записи для отметки «не приём»: id, а у старых записей без id —
/// время.
String intakeNoteKey(Note note) =>
    note.id ?? 'at:${note.entryAt.millisecondsSinceEpoch}';

/// Только настоящие приёмы (без «не приём»).
List<Intake> countedIntakes(Iterable<Intake> intakes) =>
    intakes.where((i) => i.counts).toList();

/// Единицы в тексте → как показывать.
const List<(String, String)> _units = [
  (r'мкг|mcg|µg|мкгр', 'мкг'),
  (r'мг|mg|мгр', 'мг'),
  (r'мл|ml', 'мл'),
  (r'ме|iu|me', 'МЕ'),
  (r'капс\p{L}*|caps?\p{L}*', 'капс'),
  (r'таб\p{L}*|tabs?\p{L}*', 'таб'),
  (r'кап\p{L}*|drops?', 'кап'),
  (r'шт\p{L}*|pcs', 'шт'),
  (r'гр|г|g', 'г'),
];

final String _unitPattern = _units.map((u) => '(?:${u.$1})').join('|');

String _normalizeUnit(String raw) {
  final lower = raw.toLowerCase();
  for (final (pattern, unit) in _units) {
    if (RegExp('^(?:$pattern)\$', unicode: true).hasMatch(lower)) return unit;
  }
  return raw;
}

const String _number = r'(\d+(?:[.,]\d+)?)';

/// Граница фрагмента записи: «;», перевод строки или запятая — но не
/// в числе («0,5 г»).
final RegExp _clauseEnd = RegExp(r'[;\n]|,(?!\d)|(?<!\d),');

/// Доза сразу после названия: «400 мг», «: 2», «(1.5 г)». Время «22:00»
/// не подходит.
final RegExp _doseAfter = RegExp(
  '^\\s*[-–—:(]?\\s*$_number(?![\\d:])\\s*($_unitPattern)?(?![\\p{L}])',
  unicode: true,
);

/// Доза перед названием — только с единицей: «2 капсулы».
final RegExp _doseBefore = RegExp(
  '$_number\\s*($_unitPattern)\\s*\$',
  unicode: true,
);

/// Текст для поиска: строчные, «ё» → «е» (длина не меняется).
String _normalize(String text) => text.toLowerCase().replaceAll('ё', 'е');

final RegExp _cyrillic = RegExp(r'^[а-я]+$');
final RegExp _softEnding = RegExp(r'[аеиоуыэюяйь]{1,2}$');

/// Шаблон одного слова: русское слово из 4+ букв — с окончаниями.
String _wordPattern(String word) {
  if (word.length >= 4 && _cyrillic.hasMatch(word)) {
    var stem = word.replaceFirst(_softEnding, '');
    if (stem.length < 3) stem = word;
    return '${RegExp.escape(stem)}\\p{L}{0,3}';
  }
  return RegExp.escape(word);
}

/// Шаблон названия: слова через пробел или дефис.
String _namePattern(String name) {
  final words = _normalize(
    name,
  ).split(RegExp(r'[\s\-–]+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '';
  return words.map(_wordPattern).join(r'[\s\-–]*');
}

RegExp _bounded(String pattern) =>
    RegExp('(?<![\\p{L}\\p{N}])$pattern(?![\\p{L}\\p{N}])', unicode: true);

class IntakeMatcher {
  IntakeMatcher(List<Supplement> catalog, {List<SlangEntry> slang = const []})
    : _patterns = [
        for (final s in catalog)
          for (final name in s.names)
            if (_namePattern(name) case final p when p.isNotEmpty)
              (s, _bounded(p), false),
        for (final e in slang)
          if (e.kind == SlangKind.supplement)
            if (catalog.where((s) => s.id == e.supplementId).firstOrNull
                case final s?)
              if (_namePattern(e.phrase) case final p when p.isNotEmpty)
                (s, _bounded(p), isShortSlang(e.phrase)),
      ],
      _intakeWord = _bounded(
        [
          for (final w in [
            ...intakeWords,
            for (final e in slang)
              if (e.kind == SlangKind.intake) e.phrase,
          ])
            if (_namePattern(w) case final p when p.isNotEmpty) '(?:$p)',
        ].join('|'),
      ),
      _notIntakeWord = _bounded(
        [
          for (final w in [
            ...notIntakeWords,
            for (final e in slang)
              if (e.kind == SlangKind.notIntake) e.phrase,
          ])
            if (_namePattern(w) case final p when p.isNotEmpty) '(?:$p)',
        ].join('|'),
      );

  /// Вещество, шаблон названия и нужно ли рядом слово приёма.
  final List<(Supplement, RegExp, bool)> _patterns;

  /// Любое слово приёма.
  final RegExp _intakeWord;

  /// Любое слово «не приём».
  final RegExp _notIntakeWord;

  /// Доза с единицей сразу после или перед названием: «м 400 мг»,
  /// «2 капс н». Число без единицы («м 5») не в счёт.
  static bool _doseWithUnitNear(String text, int start, int end) {
    final after = _doseAfter.firstMatch(
      text.substring(end).split(_clauseEnd).first,
    );
    if (after?.group(2) != null) return true;
    final head = text.substring(0, start).split(_clauseEnd).last;
    return _doseBefore.hasMatch(head);
  }

  /// Есть ли слово приёма во фразе, где стоит [start].
  bool _intakeNear(String text, int start) =>
      _intakeWord.hasMatch(_sentenceAt(text, start));

  /// Фраза, в которой стоит [start].
  String _sentenceAt(String text, int start) {
    var from = 0;
    for (final m in _sentenceEnd.allMatches(text)) {
      if (m.start >= start) return text.substring(from, m.start);
      from = m.end;
    }
    return text.substring(from);
  }

  bool get isEmpty => _patterns.isEmpty;

  /// Приёмы в одной записи — по порядку в тексте.
  List<Intake> find(Note note) {
    if (_patterns.isEmpty) return const [];
    final text = _normalize(note.text);
    final hits = <(Supplement, int, int)>[];
    for (final (supplement, pattern, needsIntake) in _patterns) {
      for (final m in pattern.allMatches(text)) {
        if (_notIntakeWord.hasMatch(_sentenceAt(text, m.start))) continue;
        if (needsIntake &&
            !_doseWithUnitNear(text, m.start, m.end) &&
            !_intakeNear(text, m.start)) {
          continue;
        }
        hits.add((supplement, m.start, m.end));
      }
    }
    // Сначала длинные: «магний b6» важнее «магний».
    hits.sort((a, b) => (b.$3 - b.$2).compareTo(a.$3 - a.$2));
    final taken = <(int, int)>[];
    final found = <String, (Supplement, int, int)>{};
    for (final hit in hits) {
      final (supplement, start, end) = hit;
      if (taken.any((t) => start < t.$2 && t.$1 < end)) continue;
      taken.add((start, end));
      final previous = found[supplement.id];
      if (previous == null || start < previous.$2) found[supplement.id] = hit;
    }
    final ordered = found.values.toList()..sort((a, b) => a.$2.compareTo(b.$2));
    return [
      for (final (supplement, start, end) in ordered)
        _intake(supplement, note, text, start, end),
    ];
  }

  Intake _intake(
    Supplement supplement,
    Note note,
    String text,
    int start,
    int end,
  ) {
    final notIntake = supplement.notIntakes.contains(intakeNoteKey(note));
    // До конца фрагмента (запятая, точка с запятой, перевод строки).
    final rest = text.substring(end);
    final after = _doseAfter.firstMatch(rest.split(_clauseEnd).first);
    if (after != null) {
      final unit = after.group(2);
      return Intake(
        supplement: supplement,
        note: note,
        amount: _parse(after.group(1)!),
        unit: unit == null ? supplement.unit : _normalizeUnit(unit),
        fromDefault: false,
        notIntake: notIntake,
      );
    }
    final head = text.substring(0, start).split(_clauseEnd).last;
    final before = _doseBefore.firstMatch(head);
    if (before != null) {
      return Intake(
        supplement: supplement,
        note: note,
        amount: _parse(before.group(1)!),
        unit: _normalizeUnit(before.group(2)!),
        fromDefault: false,
        notIntake: notIntake,
      );
    }
    return Intake(
      supplement: supplement,
      note: note,
      amount: supplement.dose,
      unit: supplement.unit,
      fromDefault: true,
      notIntake: notIntake,
    );
  }

  static double _parse(String number) =>
      double.parse(number.replaceAll(',', '.'));

  /// Все упоминания по веществам (id → приёмы, новые сверху), вместе
  /// с отмеченными «не приём» — считать через [countedIntakes].
  Map<String, List<Intake>> bySupplement(Iterable<Note> notes) {
    final result = <String, List<Intake>>{};
    if (_patterns.isEmpty) return result;
    for (final note in notes) {
      for (final intake in find(note)) {
        result.putIfAbsent(intake.supplement.id, () => []).add(intake);
      }
    }
    for (final list in result.values) {
      list.sort((a, b) => b.at.compareTo(a.at));
    }
    return result;
  }
}
