/// صف من public.nurse_profiles: الملف المهني العلني للممرض.
class NurseProfile {
  const NurseProfile({
    required this.providerId,
    this.yearsExperience = 0,
    this.about,
    this.languages = const ['ar'],
    this.homeVisits = true,
    this.centerVisits = false,
    this.serviceRadiusKm,
    this.maxDailyBookings,
    this.avatarPath,
    this.verificationStatus = 'unverified',
  });

  final String providerId;
  final int yearsExperience;
  final String? about;
  final List<String> languages;
  final bool homeVisits;
  final bool centerVisits;
  final int? serviceRadiusKm;
  final int? maxDailyBookings;
  final String? avatarPath;
  final String verificationStatus;

  bool get isVerified => verificationStatus == 'verified';

  factory NurseProfile.fromMap(Map<String, dynamic> map) => NurseProfile(
    providerId: map['provider_id'] as String,
    yearsExperience: (map['years_experience'] as num?)?.toInt() ?? 0,
    about: map['about'] as String?,
    languages:
        (map['languages'] as List?)?.cast<String>() ?? const <String>['ar'],
    homeVisits: (map['home_visits'] as bool?) ?? true,
    centerVisits: (map['center_visits'] as bool?) ?? false,
    serviceRadiusKm: (map['service_radius_km'] as num?)?.toInt(),
    maxDailyBookings: (map['max_daily_bookings'] as num?)?.toInt(),
    avatarPath: map['avatar_path'] as String?,
    verificationStatus: (map['verification_status'] as String?) ?? 'unverified',
  );

  Map<String, dynamic> toMap() => <String, dynamic>{
    'provider_id': providerId,
    'years_experience': yearsExperience,
    'about': about,
    'languages': languages,
    'home_visits': homeVisits,
    'center_visits': centerVisits,
    'service_radius_km': serviceRadiusKm,
    'max_daily_bookings': maxDailyBookings,
    'avatar_path': avatarPath,
  };
}

/// صف من public.nurse_credentials: ترخيص أو مؤهل.
class NurseCredential {
  const NurseCredential({
    required this.id,
    required this.kind,
    required this.title,
    this.issuer,
    this.referenceNumber,
    this.expiresOn,
    this.documentId,
    this.verificationStatus = 'unverified',
  });

  final String id;
  final String kind;
  final String title;
  final String? issuer;
  final String? referenceNumber;
  final DateTime? expiresOn;

  /// مستند الترخيص في مخزن documents، إن أُرفق.
  final String? documentId;
  final String verificationStatus;

  bool get isVerified => verificationStatus == 'verified';

  factory NurseCredential.fromMap(Map<String, dynamic> map) => NurseCredential(
    id: map['id'] as String,
    kind: (map['kind'] as String?) ?? 'license',
    title: (map['title'] as String?) ?? '',
    issuer: map['issuer'] as String?,
    referenceNumber: map['reference_number'] as String?,
    expiresOn: DateTime.tryParse((map['expires_on'] as String?) ?? ''),
    documentId: map['document_id'] as String?,
    verificationStatus: (map['verification_status'] as String?) ?? 'unverified',
  );

  Map<String, dynamic> toMap({required String providerId}) => <String, dynamic>{
    'provider_id': providerId,
    'kind': kind,
    'title': title.trim(),
    'issuer': issuer?.trim(),
    'reference_number': referenceNumber?.trim(),
    'expires_on': expiresOn?.toIso8601String().substring(0, 10),
    if (documentId != null) 'document_id': documentId,
  };
}

/// خدمة يقدّمها الممرض، مع حالتها وسعرها الحالي.
class NurseServiceItem {
  const NurseServiceItem({
    required this.providerServiceId,
    required this.serviceId,
    required this.serviceName,
    required this.approvalStatus,
    this.priceMinor,
    this.currency = 'EGP',
    this.isActive = true,
  });

  final String providerServiceId;
  final String serviceId;
  final String serviceName;
  final String approvalStatus;
  final int? priceMinor;
  final String currency;
  final bool isActive;

  bool get isApproved => approvalStatus == 'approved';
  bool get hasPrice => priceMinor != null && priceMinor! > 0;

  factory NurseServiceItem.fromMap(Map<String, dynamic> map) {
    final service = map['service'];
    final prices = map['provider_pricing'];
    Map<String, dynamic>? activePrice;
    if (prices is List) {
      for (final row in prices) {
        if (row is Map && row['effective_to'] == null) {
          activePrice = Map<String, dynamic>.from(row);
          break;
        }
      }
    }
    return NurseServiceItem(
      providerServiceId: map['id'] as String,
      serviceId: (map['service_id'] as String?) ?? '',
      serviceName: service is Map
          ? ((service['name_ar'] as String?) ??
                (service['name_en'] as String?) ??
                '')
          : '',
      approvalStatus: (map['approval_status'] as String?) ?? 'pending',
      priceMinor: (activePrice?['amount_minor'] as num?)?.toInt(),
      currency: (activePrice?['currency'] as String?) ?? 'EGP',
      isActive: (map['is_active'] as bool?) ?? true,
    );
  }
}
