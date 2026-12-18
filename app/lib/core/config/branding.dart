/// هوية التطبيق في مكان واحد.
///
/// الاسم الظاهر للمستخدم موجود في:
/// 1. `lib/l10n/app_*.arb` تحت المفتاح `appTitle` (كل الشاشات تقرأ منه).
/// 2. `android/app/src/main/res/values{,-en}/strings.xml` تحت `app_name`
///    (اسم الأيقونة على الجهاز).
/// 3. `ios/Runner/Info.plist` تحت `CFBundleDisplayName`.
///
/// تغيير الاسم يتم بأمر واحد: `scripts/rename_brand.sh "الاسم" "Name"`.
/// الأيقونة: صورة واحدة في [logoAsset]، وتوليد كل المقاسات بـ
/// `dart run flutter_launcher_icons`.
///
/// **لا تُغيَّر** `applicationId` ولا `bundle id` عند تغيير الاسم: هما ما
/// يجعل التحديث يُثبَّت فوق النسخة الموجودة.
class Branding {
  const Branding._();

  /// مفتاح الاسم في ملفات الترجمة.
  static const String nameKey = 'appTitle';

  /// صورة الشعار الوحيدة (تُستبدل عند اعتماد الشعار النهائي).
  static const String logoAsset = 'assets/branding/logo.png';

  /// اسم مورد الاسم على أندرويد.
  static const String androidLabelResource = 'app_name';

  /// معرّف التطبيق الثابت — لا يتغيّر مع الاسم.
  static const String applicationId = 'com.nursingapp.nursing_app';
}
