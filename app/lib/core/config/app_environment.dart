/// بيئة التشغيل: النكهة، وعنوان مشروع Supabase ومفتاحه العام.
///
/// كل القيم تصل وقت البناء عبر --dart-define، ولا يوجد أي سرّ في هذا الملف
/// ولا في المستودع. المفتاح المستخدم هو المفتاح العام (anon/publishable)
/// وهو مصمّم ليكون داخل التطبيق؛ المنع الحقيقي في سياسات RLS.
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
  const AppEnvironment({
    required this.flavor,
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
  });

  final AppFlavor flavor;
  final String supabaseUrl;
  final String supabaseAnonKey;

  static const String _flavorDefine = String.fromEnvironment(
    'APP_FLAVOR',
    defaultValue: 'development',
  );
  static const String _urlDefine = String.fromEnvironment('SUPABASE_URL');
  static const String _anonDefine = String.fromEnvironment('SUPABASE_ANON_KEY');

  factory AppEnvironment.fromEnvironment() => AppEnvironment(
    flavor: AppFlavor.fromValue(_flavorDefine),
    supabaseUrl: _urlDefine.trim(),
    supabaseAnonKey: _anonDefine.trim(),
  );

  factory AppEnvironment.fromValues({
    required String flavor,
    String supabaseUrl = '',
    String supabaseAnonKey = '',
  }) => AppEnvironment(
    flavor: AppFlavor.fromValue(flavor),
    supabaseUrl: supabaseUrl.trim(),
    supabaseAnonKey: supabaseAnonKey.trim(),
  );

  bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// سبب رفض الإعدادات، أو null إذا كانت صالحة.
  String? get validationError {
    if (supabaseUrl.isEmpty && supabaseAnonKey.isEmpty) {
      return 'SUPABASE_URL and SUPABASE_ANON_KEY are not set';
    }
    if (supabaseUrl.isEmpty) return 'SUPABASE_URL is empty';
    if (supabaseAnonKey.isEmpty) return 'SUPABASE_ANON_KEY is empty';
    final uri = Uri.tryParse(supabaseUrl);
    if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) {
      return 'SUPABASE_URL must be an https URL';
    }
    if (supabaseAnonKey.length < 20) return 'SUPABASE_ANON_KEY is too short';
    return null;
  }

  bool get isValid => validationError == null;

  /// نسخة آمنة للطباعة: تُخفي المفتاح.
  @override
  String toString() =>
      'AppEnvironment(flavor: ${flavor.value}, supabaseUrl: '
      '${supabaseUrl.isEmpty ? '(not set)' : supabaseUrl}, '
      'anonKey: ${_maskedKey()})';

  String _maskedKey() {
    if (supabaseAnonKey.length <= 8) return '***';
    return '${supabaseAnonKey.substring(0, 4)}…'
        '${supabaseAnonKey.substring(supabaseAnonKey.length - 4)}';
  }
}
