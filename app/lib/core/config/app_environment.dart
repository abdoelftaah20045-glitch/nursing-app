/// بيئة التشغيل: أي نسخة هذه، وإلى أي عنوان خادم تتصل لاحقًا.
///
/// كل القيم تصل وقت البناء عبر --dart-define، ولا يوجد أي سرّ في هذا الملف
/// ولا في المستودع. في هذه المرحلة لا يوجد خادم بعد، لذلك apiBaseUrl فارغ
/// ويُملأ في المرحلة التي تُربط فيها الواجهة بالخادم.
enum AppFlavor {
  development('development'),
  staging('staging'),
  production('production');

  const AppFlavor(this.value);

  final String value;

  static AppFlavor fromValue(String? value) {
    for (final flavor in AppFlavor.values) {
      if (flavor.value == value) return flavor;
    }
    return AppFlavor.development;
  }
}

class AppEnvironment {
  const AppEnvironment({required this.flavor, required this.apiBaseUrl});

  final AppFlavor flavor;

  /// عنوان الخادم لاحقًا. فارغ في مرحلة الأساس.
  final String apiBaseUrl;

  static const String _flavorDefine = String.fromEnvironment(
    'APP_FLAVOR',
    defaultValue: 'development',
  );
  static const String _apiDefine = String.fromEnvironment('API_BASE_URL');

  factory AppEnvironment.fromEnvironment() => AppEnvironment(
    flavor: AppFlavor.fromValue(_flavorDefine),
    apiBaseUrl: _apiDefine.trim(),
  );

  factory AppEnvironment.fromValues({
    required String flavor,
    String apiBaseUrl = '',
  }) => AppEnvironment(
    flavor: AppFlavor.fromValue(flavor),
    apiBaseUrl: apiBaseUrl.trim(),
  );

  bool get hasApiBaseUrl => apiBaseUrl.isNotEmpty;

  /// سبب رفض القيمة، أو null إذا كانت مقبولة.
  /// العنوان اختياري الآن، لكن إن وُجد فيجب أن يكون https.
  String? get validationError {
    if (!hasApiBaseUrl) return null;
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) {
      return 'API_BASE_URL must be an https URL';
    }
    return null;
  }

  bool get isValid => validationError == null;

  @override
  String toString() =>
      'AppEnvironment(flavor: ${flavor.value}, apiBaseUrl: '
      '${hasApiBaseUrl ? apiBaseUrl : '(not set)'})';
}
