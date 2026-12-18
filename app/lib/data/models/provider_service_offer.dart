/// خدمة يقدّمها مقدّم خدمة بسعرها الساري — الخيارات المتاحة عند الحجز.
class ProviderServiceOffer {
  const ProviderServiceOffer({
    required this.providerServiceId,
    required this.serviceId,
    required this.name,
    this.priceMinor,
    this.currency = 'EGP',
    this.durationMinutes,
  });

  final String providerServiceId;
  final String serviceId;
  final String name;
  final int? priceMinor;
  final String currency;
  final int? durationMinutes;

  factory ProviderServiceOffer.fromMap(Map<String, dynamic> map) {
    final service = map['service'];
    final pricing = map['provider_pricing'];
    final priceRow = pricing is List && pricing.isNotEmpty
        ? pricing.first
        : pricing;
    return ProviderServiceOffer(
      providerServiceId: map['id'] as String,
      serviceId: (map['service_id'] as String?) ?? '',
      name: service is Map
          ? ((service['name_ar'] as String?) ??
                (service['name_en'] as String?) ??
                '')
          : '',
      priceMinor: priceRow is Map
          ? (priceRow['amount_minor'] as num?)?.toInt()
          : null,
      currency: priceRow is Map
          ? ((priceRow['currency'] as String?) ?? 'EGP')
          : 'EGP',
      durationMinutes: (service is Map
          ? (service['duration_minutes'] as num?)?.toInt()
          : null),
    );
  }
}
