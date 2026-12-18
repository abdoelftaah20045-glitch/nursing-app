import '../models/commission_rule.dart';

class CommissionFailure implements Exception {
  const CommissionFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'CommissionFailure(${detail ?? ''})';
}

abstract class CommissionRepository {
  /// القواعد السارية الآن (effective_to is null).
  Future<List<CommissionRule>> fetchActiveRules();

  /// يضيف قاعدة. لا توجد نسبة افتراضية: النسبة تأتي من المستخدم صراحةً.
  Future<void> addRule({
    required String scope,
    required int rateBps,
    int fixedFeeMinor = 0,
    String currency = 'EGP',
    String? providerId,
    String? providerKind,
    String? institutionId,
    String? label,
  });

  /// يغلق قاعدة بتاريخ الآن، فلا تؤثر على أي حجز جديد.
  Future<void> closeRule(String ruleId);
}
