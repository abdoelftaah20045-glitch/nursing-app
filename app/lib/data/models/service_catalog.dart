/// فئة خدمة تمريضية.
class ServiceCategory {
  const ServiceCategory({required this.id, required this.nameAr, this.nameEn});

  final String id;
  final String nameAr;
  final String? nameEn;

  /// الاسم حسب لغة الواجهة، مع الرجوع للعربية.
  String nameFor(String localeCode) {
    if (localeCode == 'en') return nameEn ?? nameAr;
    return nameAr;
  }

  factory ServiceCategory.fromMap(Map<String, dynamic> map) => ServiceCategory(
    id: map['id'] as String,
    nameAr: (map['name_ar'] as String?) ?? '',
    nameEn: map['name_en'] as String?,
  );
}

/// خدمة معتمدة في المنصة، بلا سعر: السعر لكل مقدّم خدمة.
class CatalogService {
  const CatalogService({
    required this.id,
    required this.categoryId,
    required this.nameAr,
    required this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    this.durationMinutes,
    this.requiresDocument = false,
    this.requiredCredentialKind,
    this.suppliesRequired = const <String>[],
    this.locations = const <String>[],
    this.providerCount = 0,
    this.minPriceMinor,
    this.currency = 'EGP',
  });

  final String id;
  final String categoryId;
  final String nameAr;
  final String nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final int? durationMinutes;
  final bool requiresDocument;
  final String? requiredCredentialKind;
  final List<String> suppliesRequired;
  final List<String> locations;
  final int providerCount;
  final int? minPriceMinor;
  final String currency;

  String nameFor(String localeCode) => localeCode == 'en' ? nameEn : nameAr;

  String? descriptionFor(String localeCode) =>
      localeCode == 'en' ? (descriptionEn ?? descriptionAr) : descriptionAr;

  factory CatalogService.fromMap(Map<String, dynamic> map) => CatalogService(
    id: map['id'] as String,
    categoryId: (map['category_id'] as String?) ?? '',
    nameAr: (map['name_ar'] as String?) ?? '',
    nameEn: (map['name_en'] as String?) ?? '',
    descriptionAr: map['description_ar'] as String?,
    descriptionEn: map['description_en'] as String?,
    durationMinutes: (map['default_duration_minutes'] as num?)?.toInt(),
    requiresDocument: (map['requires_document'] as bool?) ?? false,
    requiredCredentialKind: map['required_credential_kind'] as String?,
    suppliesRequired:
        (map['supplies_required'] as List?)?.cast<String>() ?? const <String>[],
    locations:
        (map['service_locations'] as List?)?.cast<String>() ?? const <String>[],
    providerCount: (map['provider_count'] as num?)?.toInt() ?? 0,
    minPriceMinor: (map['min_price_minor'] as num?)?.toInt(),
    currency: (map['currency'] as String?) ?? 'EGP',
  );
}
