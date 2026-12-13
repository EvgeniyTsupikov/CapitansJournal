// Зашифрованный ZIP: экспорт с паролем и импорт с ним.

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_test_logger/features/export/data/markdown_export.dart';
import 'package:flutter_test_logger/features/import/data/zip_import.dart';

void main() {
  final bytes = MarkdownExport.buildZip(
    notes: const [],
    backup: {'k': 'v'},
    exportedAt: DateTime(2026, 1, 1),
    password: 'секрет',
  );

  test('без пароля — просят пароль', () {
    expect(
      () => parseZipImport(bytes),
      throwsA(
        isA<ZipPasswordException>().having((e) => e.wrong, 'wrong', false),
      ),
    );
  });

  test('чужой пароль — неверный пароль', () {
    expect(
      () => parseZipImport(bytes, password: 'нет'),
      throwsA(
        isA<ZipPasswordException>().having((e) => e.wrong, 'wrong', true),
      ),
    );
  });

  test('верный пароль — архив читается', () {
    final r = parseZipImport(bytes, password: 'секрет');
    expect(r.backup, isNotNull);
  });

  test('данные в архиве не читаются как открытый текст', () {
    expect(String.fromCharCodes(bytes).contains('captains-journal'), isFalse);
  });
}
