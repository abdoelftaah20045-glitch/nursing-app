import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حارس: لا نصوص واجهة مكتوبة داخل الشاشات. كل نص يمر من ملفات الترجمة.
/// الاستثناء الوحيد: أسماء اللغات بلغتها (endonyms) في ملف واحد معروف.
void main() {
  test('لا نصوص عربية مكتوبة داخل الكود خارج ملفات الترجمة', () {
    // أسماء اللغات، وبيانات العرض التجريبي: محتوى بيانات لا نصوص واجهة.
    final allowed = <String>{'lib/core/localization/language_names.dart'};
    const demoDataDir = 'lib/data/demo/';

    final arabicInQuotes = RegExp(
      "(['\"])[^'\"\\n]*[\\u0600-\\u06FF][^'\"\\n]*\\1",
    );
    final offenders = <String>[];

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity.path.startsWith(demoDataDir)) continue;
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll('\\', '/');
      if (path.contains('/l10n/')) continue;
      if (allowed.contains(path)) continue;

      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final trimmed = lines[i].trimLeft();
        if (trimmed.startsWith('//')) continue;
        if (arabicInQuotes.hasMatch(lines[i])) {
          offenders.add('$path:${i + 1}');
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'نصوص عربية داخل الكود بدل ملفات الترجمة: ${offenders.join(', ')}',
    );
  });
}
