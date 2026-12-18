/// قاعدة أسبوعية متكررة لأوقات عمل مقدّم الخدمة.
class AvailabilityRule {
  const AvailabilityRule({
    required this.id,
    required this.providerId,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
    this.isActive = true,
  });

  final String id;
  final String providerId;

  /// 0 = الأحد ... 6 = السبت، نفس ترتيب قاعدة البيانات.
  final int weekday;
  final int startMinutes;
  final int endMinutes;
  final bool isActive;

  String get startLabel => formatMinutes(startMinutes);

  String get endLabel => formatMinutes(endMinutes);

  static String formatMinutes(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  /// قيمة time كما يقبلها Postgres.
  static String timeOf(int minutes) => '${formatMinutes(minutes)}:00';

  /// يحوّل weekday في Dart (1 = الاثنين ... 7 = الأحد) إلى ترتيب قاعدة البيانات.
  static int fromDartWeekday(int dartWeekday) => dartWeekday % 7;

  static int parseMinutes(String value) {
    final parts = value.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  factory AvailabilityRule.fromMap(Map<String, dynamic> map) =>
      AvailabilityRule(
        id: map['id'] as String,
        providerId: map['provider_id'] as String,
        weekday: (map['weekday'] as num).toInt(),
        startMinutes: parseMinutes(map['start_time'] as String),
        endMinutes: parseMinutes(map['end_time'] as String),
        isActive: (map['is_active'] as bool?) ?? true,
      );
}
