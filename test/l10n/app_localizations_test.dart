// test/l10n/app_localizations_test.dart
//
// Названия языков в выборе языка переведены на всех языках интерфейса.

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
}
