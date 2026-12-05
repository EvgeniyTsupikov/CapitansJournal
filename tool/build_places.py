#!/usr/bin/env python3
"""Собирает словарь городов для вкладки «Локации».

Источник — GeoNames (города от 15 000 жителей, лицензия CC BY 4.0) через
пакет geonamescache, названия стран — из CLDR через пакет babel.

Запуск (один раз, результат коммитится в репозиторий):
    python3 -m venv /tmp/geo && /tmp/geo/bin/pip install geonamescache babel
    /tmp/geo/bin/python tool/build_places.py

Результат:
    assets/places/cities.tsv.gz  — строка на город:
        id <TAB> код страны <TAB> население <TAB> название <TAB> название …
        (названия на латинице и кириллице, без кодов аэропортов и т. п.)
    assets/places/countries.json — {"ru": {"DE": "Германия", …}, "uk": …, "de": …, "en": …}
"""

import gzip
import json
import re
from pathlib import Path

import geonamescache
from babel import Locale

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "places"

# Латиница (с диакритикой) и кириллица, пробел, точка, дефис, апостроф.
NAME = re.compile(r"^[A-Za-zÀ-ɏЀ-ӿ'’ .\-]+$")
LANGS = ["ru", "uk", "de", "en"]


def good_name(name: str) -> bool:
    if not 2 <= len(name) <= 40 or not NAME.match(name):
        return False
    # Коды вроде MUC, BER — не названия.
    return not (name.isupper() and len(name) <= 4)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    cities = geonamescache.GeonamesCache().get_cities().values()
    lines = []
    country_codes = set()
    for city in sorted(cities, key=lambda c: int(c["geonameid"])):
        names = {city["name"]}
        names.update(a for a in city["alternatenames"] if good_name(a))
        names = sorted(n for n in names if good_name(n) or n == city["name"])
        country_codes.add(city["countrycode"])
        lines.append("\t".join(
            [str(city["geonameid"]), city["countrycode"], str(city["population"])]
            + names))
    data = ("\n".join(lines) + "\n").encode("utf-8")
    # mtime=0 — одинаковый файл при одинаковых данных.
    (OUT / "cities.tsv.gz").write_bytes(gzip.compress(data, 9, mtime=0))

    countries = {}
    for lang in LANGS:
        territories = Locale(lang).territories
        countries[lang] = {
            code: territories[code]
            for code in sorted(country_codes) if code in territories
        }
    (OUT / "countries.json").write_text(
        json.dumps(countries, ensure_ascii=False, sort_keys=True, indent=0) + "\n",
        encoding="utf-8")
    print(f"городов: {len(lines)}, стран: {len(country_codes)}, "
          f"cities.tsv.gz: {(OUT / 'cities.tsv.gz').stat().st_size} байт")


if __name__ == "__main__":
    main()
