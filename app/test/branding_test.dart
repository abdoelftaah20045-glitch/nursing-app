import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/core/config/branding.dart';

/// الاسم الظاهر للمستخدم موجود في ثلاث نقاط. هذا الاختبار يمنع أن تتباعد
/// صدفةً: تغيير الاسم يتم من `scripts/rename_brand.sh` فقط.
void main() {
  String arbTitle(String lang) {
    final file = File('lib/l10n/app_$lang.arb');
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return (data[Branding.nameKey] as String?) ?? '';
  }

  test('كل ملفات الترجمة فيها اسم غير فاضي', () {
    for (final lang in ['ar', 'en', 'de', 'es', 'fr']) {
      expect(arbTitle(lang), isNotEmpty, reason: lang);
    }
  });

  test('اسم أندرويد يطابق الاسم العربي', () {
    final file = File('android/app/src/main/res/values/strings.xml');
    final text = file.readAsStringSync();
    expect(
      text,
      contains('<string name="app_name">${arbTitle('ar')}</string>'),
    );
  });

  test('اسم iOS يطابق الاسم اللاتيني', () {
    final file = File('ios/Runner/Info.plist');
    final text = file.readAsStringSync();
    final match = RegExp(
      r'<key>CFBundleDisplayName</key>\s*<string>(.*?)</string>',
      dotAll: true,
    ).firstMatch(text);
    expect(match?.group(1), arbTitle('en'));
  });

  test('معرّف التطبيق ثابت ولا علاقة له بالاسم', () {
    final gradle = File('android/app/build.gradle.kts').existsSync()
        ? File('android/app/build.gradle.kts').readAsStringSync()
        : File('android/app/build.gradle').readAsStringSync();
    expect(gradle, contains(Branding.applicationId));
  });

  test('صورة الشعار موجودة في المسار المعلن', () {
    expect(File(Branding.logoAsset).existsSync(), isTrue);
  });
}
