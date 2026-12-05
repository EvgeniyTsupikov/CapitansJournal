// lib/features/places/data/place_detector.dart
//
// Поиск городов в тексте записи: «Прибыл в Мюнхен», «Отправился из
// Мюнхена», «Arrived in Berlin», «Fahre nach Hof».
//
// Город ищется только после предлога места (в, из, до, через, in, nach…)
// и только если слово написано с заглавной буквы — так обычные слова
// («в Мире», «из дома») не принимаются за города. Команды вида
// `#location: …` не разбираются — это уже заданная вручную локация.

import 'package:flutter_test_logger/features/places/data/gazetteer.dart';

/// Предлоги, после которых обычно стоит название места.
const Set<String> placePrepositions = {
  // Русский и украинский.
  'в', 'во', 'из', 'изо', 'до', 'через', 'у', 'з', 'із', 'зі', 'під', 'под',
  'около', 'возле', 'біля',
  // Немецкий.
  'in', 'im', 'nach', 'aus', 'von', 'bis', 'bei', 'über',
  // Английский.
  'to', 'from', 'at', 'via', 'into',
};

/// Самая длинная фраза-название, которую пробуем: «Франкфурт на Майне»,
/// «Rio de Janeiro».
const int _maxPhraseWords = 3;

final RegExp _command = RegExp(r'#[\w-]+:[^\n#]*', unicode: true);
final RegExp _word = RegExp(r"[\p{L}][\p{L}\-'’]*", unicode: true);

/// Города в тексте по порядку упоминания. [preferCountry] — страна, где
/// вы были до этого: при одинаковых названиях выбирается город оттуда.
/// Страна каждого найденного города становится предпочтительной для
/// следующих.
List<PlaceMatch> detectPlaces(
  String text,
  Gazetteer gazetteer, {
  String? preferCountry,
}) {
  final words = [
    for (final m in _word.allMatches(text.replaceAll(_command, ' '))) m[0]!,
  ];
  final found = <PlaceMatch>[];
  var country = preferCountry;
  var i = 1;
  while (i < words.length) {
    if (!placePrepositions.contains(words[i - 1].toLowerCase()) ||
        !_isCapitalized(words[i])) {
      i++;
      continue;
    }
    PlaceMatch? match;
    var length = 0;
    for (var n = _maxPhraseWords; n >= 1 && match == null; n--) {
      if (i + n > words.length) continue;
      final phrase = words.sublist(i, i + n);
      // Последнее слово многословного названия тоже с заглавной.
      if (!_isCapitalized(phrase.last)) continue;
      match = gazetteer.find(phrase.join(' '), preferCountry: country);
      length = n;
    }
    if (match != null) {
      found.add(match.copyWith(
        quote: [words[i - 1], ...words.sublist(i, i + length)].join(' '),
      ));
      country = match.city.country;
      i += length;
    } else {
      i++;
    }
  }
  return found;
}

bool _isCapitalized(String word) {
  final first = word[0];
  return first != first.toLowerCase() && first == first.toUpperCase();
}
