import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/l10n/generated/app_localizations.dart';

void main() {
  final dir = Directory('lib/l10n');
  final files =
      dir
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.arb'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  Map<String, dynamic> load(File file) =>
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

  Set<String> messageKeys(Map<String, dynamic> data) =>
      data.keys.where((key) => !key.startsWith('@')).toSet();

  test('خمس لغات وملف عربي هو الأصل', () {
    expect(files.length, 5);
    expect(files.any((file) => file.path.endsWith('app_ar.arb')), isTrue);
  });

  test('كل اللغات تحتوي نفس المفاتيح بلا نص فارغ', () {
    final template = load(
      files.firstWhere((f) => f.path.endsWith('app_ar.arb')),
    );
    final templateKeys = messageKeys(template);

    for (final file in files) {
      final data = load(file);
      expect(
        messageKeys(data),
        templateKeys,
        reason: 'مفاتيح ${file.path} لا تطابق الملف العربي',
      );
      for (final key in templateKeys) {
        expect(
          (data[key] as String).trim(),
          isNotEmpty,
          reason: 'النص $key فارغ في ${file.path}',
        );
      }
      expect(data['@@locale'], isA<String>());
    }
  });

  test('اللغات المدعومة في الكود هي نفسها الملفات', () {
    final codes = AppLocalizations.supportedLocales
        .map((locale) => locale.languageCode)
        .toSet();
    expect(codes, {'ar', 'en', 'fr', 'es', 'de'});
    expect(AppLocalizations.supportedLocales.first.languageCode, 'ar');
  });
}
