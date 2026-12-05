// test/features/places/place_data_test.dart
//
// Определение городов по тексту на маленьком словаре: падежи, предлоги,
// одноимённые города, маршрут дня, форматы и предположения.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_test_logger/features/notes/models/note.dart';
import 'package:flutter_test_logger/features/places/data/gazetteer.dart';
import 'package:flutter_test_logger/features/places/data/place_detector.dart';
import 'package:flutter_test_logger/features/places/data/place_route.dart';
import 'package:flutter_test_logger/features/places/data/place_suggestions.dart';

const _tsv = '''
1\tDE\t1500000\tMunich\tMünchen\tМюнхен
2\tDE\t45000\tHof\tХоф
3\tDE\t3400000\tBerlin\tБерлин
4\tCZ\t1100000\tPrague\tПрага\tПраг
5\tUA\t2900000\tKyiv\tКиев\tКиеву\tКиїв
6\tUS\t20000\tBerlin\tБерлин
7\tDE\t700000\tFrankfurt am Main\tФранкфурт-на-Майне
8\tUS\t8000000\tNew York\tНью-Йорк
''';

String _country(String code) =>
    const {'DE': 'Германия', 'CZ': 'Чехия', 'UA': 'Украина', 'US': 'США'}[code]!;

void main() {
  final g = Gazetteer.parse(_tsv);

  List<String> names(String text, {String? prefer}) =>
      detectPlaces(text, g, preferCountry: prefer).map((p) => p.name).toList();

  Note note(String text, int hour, {int day = 5}) =>
      Note(text: text, createdAt: DateTime(2026, 12, day, hour));

  group('nominativeCandidates', () {
    test('женский род на -а идёт раньше основы', () {
      final forms = nominativeCandidates('Праге');
      expect(forms.indexOf('Прага'), lessThan(forms.indexOf('Праг')));
    });

    test('слово как есть — последним', () {
      expect(nominativeCandidates('Киеву').last, 'Киеву');
      expect(nominativeCandidates('Киеву'), contains('Киев'));
    });

    test('украинское чередование', () {
      expect(nominativeCandidates('Києві'), contains('Київ'));
      expect(nominativeCandidates('Львові'), contains('Львів'));
    });
  });

  group('detectPlaces', () {
    test('падежи после предлогов, начальная форма в результате', () {
      expect(names('Отправился из Мюнхена'), ['Мюнхен']);
      expect(names('Прибыл в Хоф'), ['Хоф']);
      expect(names('Ночую в Берлине'), ['Берлин']);
      expect(names('Еду в Прагу, потом из Праги домой'), ['Прага', 'Прага']);
      expect(names('Прилетел в Киев'), ['Киев']);
      expect(names('Звонил Киеву'), isEmpty, reason: 'нет предлога');
      expect(names('Еду к Киеву'), isEmpty, reason: '«к» — не место');
      expect(names('Был в Києві'), ['Київ']);
    });

    test('немецкий и английский', () {
      expect(names('Fahre nach München'), ['München']);
      expect(names('Arrived in Berlin'), ['Berlin']);
    });

    test('составные названия', () {
      expect(names('Прибыл во Франкфурт-на-Майне'), ['Франкфурт-на-Майне']);
      expect(names('Arrived in New York today'), ['New York']);
    });

    test('без заглавной буквы и без предлога — не город', () {
      expect(names('ходил в берлин'), isEmpty);
      expect(names('Берлин — красивый город'), isEmpty);
    });

    test('команда #location не разбирается', () {
      expect(names('#location: в Берлине\nужин'), isEmpty);
    });

    test('одноимённые города: сначала страна поездки, потом население', () {
      expect(
        detectPlaces('в Берлине', g, preferCountry: 'US').single.city.id,
        6,
      );
      expect(detectPlaces('в Берлине', g).single.city.id, 3);
      expect(
        detectPlaces('из Хофа в Берлин', g, preferCountry: 'US')[1].city.id,
        3,
        reason: 'после Хофа страна поездки — Германия',
      );
    });
  });

  group('маршрут дня', () {
    final trip = [
      note('Отправился из Мюнхена', 8),
      note('Прибыл в Хоф', 11),
      note('Еду дальше', 12),
      note('Прибыл в Берлин', 15),
    ];

    test('пример из поездки', () {
      final route = dayRoute(trip, g);
      expect(
        formatRoute(route, RouteFormat.byCountry, _country),
        'Германия: Мюнхен → Хоф → Берлин',
      );
    });

    test('записи берутся по времени, повторы подряд — один раз', () {
      final route = dayRoute(
        [note('Прибыл в Берлин', 15), note('Утро в Мюнхене', 8),
         note('Выехал из Мюнхена', 9)],
        g,
      );
      expect(route.map((p) => p.name), ['Мюнхен', 'Берлин']);
    });

    test('форматы', () {
      final route = dayRoute(
        [note('Из Мюнхена', 8), note('Прибыл в Хоф', 10), note('Прибыл в Прагу', 18)],
        g,
      );
      expect(formatRoute(route, RouteFormat.byCountry, _country),
          'Германия: Мюнхен → Хоф; Чехия: Прага');
      expect(formatRoute(route, RouteFormat.withCountry, _country),
          'Мюнхен (Германия) → Хоф (Германия) → Прага (Чехия)');
      expect(formatRoute(route, RouteFormat.citiesOnly, _country),
          'Мюнхен → Хоф → Прага');
    });

    test('один город — «город, страна»', () {
      final route = dayRoute([note('Прибыл в Мюнхен', 9)], g);
      for (final f in [RouteFormat.byCountry, RouteFormat.withCountry]) {
        expect(formatRoute(route, f, _country), 'Мюнхен, Германия');
      }
      expect(formatRoute(route, RouteFormat.citiesOnly, _country), 'Мюнхен');
    });
  });

  group('placeSuggestions', () {
    List<PlaceSuggestion> suggest(List<Note> notes,
            {Map<String, String> decisions = const {}}) =>
        placeSuggestions(notes, g,
            format: RouteFormat.byCountry,
            countryName: _country,
            decisions: decisions);

    test('дни с городами, от нового к старому', () {
      final result = suggest([
        note('Прибыл в Мюнхен', 9, day: 3),
        note('Просто день', 9, day: 4),
        note('Прибыл в Берлин', 9, day: 5),
      ]);
      expect(result.map((s) => s.text), ['Берлин, Германия', 'Мюнхен, Германия']);
    });

    test('уже записанная такая же локация — не предлагается', () {
      expect(
        suggest([note('#location: Мюнхен, Германия\nПрибыл в Мюнхен', 9)]),
        isEmpty,
      );
    });

    test('другая локация — предлагается и показывает текущую', () {
      final s = suggest([note('#location: Дом\nПрибыл в Мюнхен', 9)]).single;
      expect(s.current, 'Дом');
      expect(s.text, 'Мюнхен, Германия');
    });

    test('разобранный маршрут не возвращается, новый город — возвращает', () {
      final day = [note('Прибыл в Мюнхен', 9)];
      final first = suggest(day).single;
      final decided = {'2026-12-05': first.signature};
      expect(suggest(day, decisions: decided), isEmpty);
      expect(
        suggest([...day, note('Прибыл в Хоф', 12)], decisions: decided),
        hasLength(1),
      );
    });

    test('страна вчерашнего дня помогает выбрать одноимённый город', () {
      final result = suggest([
        note('Прибыл в Нью-Йорк', 9, day: 4),
        note('Прибыл в Берлин', 9, day: 5),
      ]);
      expect(result.first.route.single.city.id, 6);
    });
  });

  test('PlaceDecisions сохраняет решения', () async {
    SharedPreferences.setMockInitialValues({});
    final s = placeSuggestions([note('Прибыл в Мюнхен', 9)], g,
            format: RouteFormat.byCountry, countryName: _country)
        .single;
    await (await PlaceDecisions.load()).decide(s);
    expect((await PlaceDecisions.load()).decided, {'2026-12-05': '1'});
  });
}
