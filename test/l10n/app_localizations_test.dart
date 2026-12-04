// test/l10n/app_localizations_test.dart
//
// Переводы: все ARB-файлы содержат одни и те же ключи, названия языков
// и формы множественного числа выводятся правильно.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_logger/l10n/app_localizations.dart';

void main() {
  for (final code in ['ru', 'en', 'uk', 'de']) {
    test('названия языков на "$code"', () async {
      final l10n = await AppLocalizations.delegate.load(Locale(code));
      expect(l10n.russian, 'Русский');
      expect(l10n.english, 'English');
      expect(l10n.ukrainian, 'Українська');
      expect(l10n.german, 'Deutsch');
    });
  }

  test('во всех ARB-файлах одинаковые ключи', () {
    Set<String> keys(String code) {
      final json = jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
          as Map<String, dynamic>;
      return json.keys.where((k) => !k.startsWith('@')).toSet();
    }

    final template = keys('ru');
    for (final code in ['en', 'uk', 'de']) {
      expect(keys(code), template, reason: 'app_$code.arb');
    }
  });

  test('множественное число в корзине', () async {
    final ru = await AppLocalizations.delegate.load(const Locale('ru'));
    expect(ru.trashDeletedIn(1), 'Будет удалено через: 1 день');
    expect(ru.trashDeletedIn(3), 'Будет удалено через: 3 дня');
    expect(ru.trashDeletedIn(11), 'Будет удалено через: 11 дней');
    expect(ru.trashDeletedIn(21), 'Будет удалено через: 21 день');
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    expect(en.trashDeletedIn(1), 'Will be deleted in: 1 day');
    expect(en.trashDeletedIn(5), 'Will be deleted in: 5 days');
  });

  test('названия месяцев', () async {
    final uk = await AppLocalizations.delegate.load(const Locale('uk'));
    expect(uk.monthName('3'), 'Березень');
    final de = await AppLocalizations.delegate.load(const Locale('de'));
    expect(de.monthName('12'), 'Dezember');
  });
}
