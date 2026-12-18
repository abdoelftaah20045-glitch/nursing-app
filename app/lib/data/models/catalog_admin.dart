/// خدمة كما تظهر للإدارة (تشمل غير المفعّلة).
class AdminServiceItem {
  const AdminServiceItem({
    required this.id,
    required this.categoryId,
    required this.nameAr,
    required this.nameEn,
    this.isActive = true,
    this.durationMinutes,
    this.requiresDocument = false,
    this.requiredCredentialKind,
  });

  final String id;
  final String categoryId;
  final String nameAr;
  final String nameEn;
  final bool isActive;
  final int? durationMinutes;
  final bool requiresDocument;
  final String? requiredCredentialKind;

  factory AdminServiceItem.fromMap(Map<String, dynamic> map) =>
      AdminServiceItem(
        id: map['id'] as String,
        categoryId: (map['category_id'] as String?) ?? '',
        nameAr: (map['name_ar'] as String?) ?? '',
        nameEn: (map['name_en'] as String?) ?? '',
        isActive: (map['is_active'] as bool?) ?? true,
        durationMinutes: (map['default_duration_minutes'] as num?)?.toInt(),
        requiresDocument: (map['requires_document'] as bool?) ?? false,
        requiredCredentialKind: map['required_credential_kind'] as String?,
      );
}

/// قسم داخل مؤسسة.
class InstitutionDepartment {
  const InstitutionDepartment({required this.id, required this.name});

  final String id;
  final String name;

  factory InstitutionDepartment.fromMap(Map<String, dynamic> map) =>
      InstitutionDepartment(
        id: map['id'] as String,
        name: (map['name'] as String?) ?? '',
      );
}

/// خدمة مقدّمة من مؤسسة مع سعرها الحالي.
class InstitutionServiceItem {
  const InstitutionServiceItem({
    required this.providerServiceId,
    required this.serviceId,
    required this.serviceName,
    this.priceMinor,
    this.currency = 'EGP',
    this.isActive = true,
  });

  final String providerServiceId;
  final String serviceId;
  final String serviceName;
  final int? priceMinor;
  final String currency;
  final bool isActive;

  factory InstitutionServiceItem.fromMap(Map<String, dynamic> map) {
    final service = map['service'];
    final pricing = map['provider_pricing'];
    Map<String, dynamic>? current;
    if (pricing is List) {
      for (final row in pricing) {
        if (row is Map && row['effective_to'] == null) {
          current = Map<String, dynamic>.from(row);
        }
      }
    }
    return InstitutionServiceItem(
      providerServiceId: map['id'] as String,
      serviceId: (map['service_id'] as String?) ?? '',
      serviceName: service is Map
          ? ((service['name_ar'] as String?) ?? '')
          : '',
      priceMinor: (current?['amount_minor'] as num?)?.toInt(),
      currency: (current?['currency'] as String?) ?? 'EGP',
      isActive: (map['is_active'] as bool?) ?? true,
    );
  }
}
