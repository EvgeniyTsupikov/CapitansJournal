// lib/features/places/data/gazetteer.dart
//
// Словарь городов для определения локации по тексту записей.
// Данные — `assets/places/cities.tsv.gz` (GeoNames, города от 15 000
// жителей), собираются скриптом `tool/build_places.py`.
//
// Названия городов в записях стоят в разных падежах («из Мюнхена»,
// «в Берлине», «у Києві»), поэтому поиск пробует начальные формы слова:
// [nominativeCandidates].

/// Город из словаря.
class City {
  const City(this.id, this.country, this.population);

  /// Идентификатор GeoNames.
  final int id;

  /// Код страны (ISO 3166-1, например `DE`).
  final String country;

  final int population;
}

/// Найденный город и его название в начальной форме — так, как оно
/// записано в словаре (на языке, которым пользовались в записи).
class PlaceMatch {
  const PlaceMatch(
    this.city,
    this.name, {
    this.ambiguous = false,
    this.quote,
    this.noteId,
  });

  final City city;
  final String name;

  /// Городов с таким названием несколько — выбран один из них.
  final bool ambiguous;

  /// Фраза из записи, по которой найден город («из Мюнхена»).
  final String? quote;

  /// id записи, где найден город.
  final String? noteId;

  PlaceMatch copyWith({String? quote, String? noteId}) => PlaceMatch(
        city,
        name,
        ambiguous: ambiguous,
        quote: quote ?? this.quote,
        noteId: noteId ?? this.noteId,
      );
}

class _Entry {
  _Entry(this.name);

  /// Название в словаре (с исходным регистром).
  final String name;
  final List<int> cities = [];
}

class Gazetteer {
  Gazetteer._(this.cities, this._byName);

  /// Разбирает словарь: строка на город,
  /// `id <TAB> страна <TAB> население <TAB> название <TAB> …`.
  factory Gazetteer.parse(String tsv) {
    final cities = <City>[];
    final byName = <String, _Entry>{};
    for (final line in tsv.split('\n')) {
      if (line.isEmpty) continue;
      final parts = line.split('\t');
      if (parts.length < 4) continue;
      final index = cities.length;
      cities.add(City(
        int.parse(parts[0]),
        parts[1],
        int.tryParse(parts[2]) ?? 0,
      ));
      for (var i = 3; i < parts.length; i++) {
        final name = parts[i];
        final entry = byName.putIfAbsent(name.toLowerCase(), () => _Entry(name));
        if (!entry.cities.contains(index)) entry.cities.add(index);
      }
    }
    return Gazetteer._(cities, byName);
  }

  final List<City> cities;
  final Map<String, _Entry> _byName;

  /// Город по фразе из записи («Мюнхена», «Нью-Йорке», «München»).
  ///
  /// Падежное окончание определяется по последнему слову фразы. Если
  /// городов с таким названием несколько, берётся город из страны
  /// [preferCountry] (там, где вы уже были), иначе — самый крупный.
  PlaceMatch? find(String phrase, {String? preferCountry}) {
    final words = phrase.split(' ');
    final head = words.sublist(0, words.length - 1).join(' ');
    for (final last in nominativeCandidates(words.last)) {
      final candidate = head.isEmpty ? last : '$head $last';
      final entry = _byName[candidate.toLowerCase()];
      if (entry == null) continue;
      City? best;
      for (final index in entry.cities) {
        final city = cities[index];
        if (best == null || _better(city, best, preferCountry)) best = city;
      }
      // Неоднозначно, если есть другой одноимённый город сопоставимого
      // размера (Франкфурт-на-Майне и на-Одере), а не крошечный тёзка
      // (Берлин в Германии и в США).
      final ambiguous = entry.cities.any((index) {
        final other = cities[index];
        return other.id != best!.id &&
            other.population * 10 >= best.population;
      });
      return PlaceMatch(best!, entry.name, ambiguous: ambiguous);
    }
    return null;
  }

  static bool _better(City a, City b, String? preferCountry) {
    final aHome = a.country == preferCountry;
    final bHome = b.country == preferCountry;
    if (aHome != bHome) return aHome;
    return a.population > b.population;
  }
}

// Окончания русского и украинского языков, от длинных к коротким.
const List<String> _endings = [
  'ами', 'ями', 'ою', 'ею', 'ой', 'ей', 'ом', 'ем', 'ам', 'ям', 'ах', 'ях',
  'ии', 'ию', 'ії', 'ію', 'а', 'я', 'у', 'ю', 'е', 'є', 'і', 'и', 'ы',
];

/// Возможные начальные формы слова в порядке проверки.
///
/// Сначала — формы с отброшенным падежным окончанием: женский род на -а/-я
/// («Праге» → «Прага»), затем основа без окончания («Мюнхена» → «Мюнхен»),
/// с мягким знаком («Казани» → «Казань») и с украинским чередованием
/// о/е → і, є → ї («Києві» → «Київ», «Львові» → «Львів»). Само слово —
/// последним: в словаре встречаются и падежные формы («Киеву»), а
/// показывать хочется начальную.
List<String> nominativeCandidates(String word) {
  final result = <String>[];
  void add(String form) {
    if (form.length >= 2 && !result.contains(form)) result.add(form);
  }

  final lower = word.toLowerCase();
  for (final ending in _endings) {
    if (!lower.endsWith(ending)) continue;
    final stem = word.substring(0, word.length - ending.length);
    if (stem.length < 2) continue;
    // '$stemа' — основа и «а»: кириллица не входит в имя переменной.
    add('$stemа');
    add('$stemя');
    add(stem);
    add('$stemь');
    add('$stemия');
    final alternated = _ukrainianAlternation(stem);
    if (alternated != null) add(alternated);
  }
  add(word);
  return result;
}

/// «Києв» → «Київ», «Львов» → «Львів»: последняя о/е/є перед согласной.
String? _ukrainianAlternation(String stem) {
  final last = stem.length - 2;
  if (last < 0) return null;
  final vowel = stem[last];
  final replacement = switch (vowel) {
    'о' || 'е' => 'і',
    'є' => 'ї',
    _ => null,
  };
  if (replacement == null) return null;
  return '${stem.substring(0, last)}$replacement${stem.substring(last + 1)}';
}
