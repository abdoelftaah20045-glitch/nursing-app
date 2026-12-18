/// قاعدة عمولة متغيرة يديرها المشرف العام أو موظف المؤسسة.
class CommissionRule {
  const CommissionRule({
    required this.id,
    required this.scope,
    required this.rateBps,
    this.fixedFeeMinor = 0,
    this.currency = 'EGP',
    this.providerId,
    this.providerKind,
    this.institutionId,
    this.label,
    this.effectiveFrom,
  });

  final String id;

  /// platform أو institution (النطاق في قاعدة البيانات).
  final String scope;

  /// 10000 = 100%. القيمة كما هي، بلا نسبة افتراضية.
  final int rateBps;
  final int fixedFeeMinor;
  final String currency;
  final String? providerId;
  final String? providerKind;
  final String? institutionId;
  final String? label;
  final DateTime? effectiveFrom;

  double get ratePercent => rateBps / 100;

  /// النطاق الفعلي: اتفاق خاص يتجاوز المؤسسة والنوع والمنصة.
  String get effectiveScope {
    if (providerId != null) return 'provider';
    if (institutionId != null) return 'institution';
    if (providerKind != null) return 'provider_kind';
    return 'platform';
  }

  factory CommissionRule.fromMap(Map<String, dynamic> map) => CommissionRule(
    id: map['id'] as String,
    scope: (map['scope'] as String?) ?? 'platform',
    rateBps: (map['rate_bps'] as num?)?.toInt() ?? 0,
    fixedFeeMinor: (map['fixed_fee_minor'] as num?)?.toInt() ?? 0,
    currency: (map['currency'] as String?) ?? 'EGP',
    providerId: map['provider_id'] as String?,
    providerKind: map['provider_kind'] as String?,
    institutionId: map['institution_id'] as String?,
    label: map['label'] as String?,
    effectiveFrom: DateTime.tryParse(
      (map['effective_from'] as String?) ?? '',
    )?.toLocal(),
  );
}
