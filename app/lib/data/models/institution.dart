/// صف من public.institutions: المستأجر (وكالة أو مستشفى).
class Institution {
  const Institution({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    this.contactEmail,
    this.contactPhone,
    this.addressLine,
    this.city,
    this.timezone = 'Africa/Cairo',
  });

  final String id;
  final String name;
  final String type;
  final String status;
  final String? contactEmail;
  final String? contactPhone;
  final String? addressLine;
  final String? city;
  final String timezone;

  bool get isAgency => type == 'agency';

  bool get isApproved => status == 'active';

  factory Institution.fromMap(Map<String, dynamic> map) => Institution(
    id: map['id'] as String,
    name: (map['name'] as String?) ?? '',
    type: (map['type'] as String?) ?? 'agency',
    status: (map['status'] as String?) ?? 'pending',
    contactEmail: map['contact_email'] as String?,
    contactPhone: map['contact_phone'] as String?,
    addressLine: map['address_line'] as String?,
    city: map['city'] as String?,
    timezone: (map['timezone'] as String?) ?? 'Africa/Cairo',
  );
}

/// فرع من فروع المؤسسة.
class InstitutionBranch {
  const InstitutionBranch({
    required this.id,
    required this.name,
    this.city,
    this.addressLine,
    this.phone,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String? city;
  final String? addressLine;
  final String? phone;
  final bool isActive;

  factory InstitutionBranch.fromMap(Map<String, dynamic> map) =>
      InstitutionBranch(
        id: map['id'] as String,
        name: (map['name'] as String?) ?? '',
        city: map['city'] as String?,
        addressLine: map['address_line'] as String?,
        phone: map['phone'] as String?,
        isActive: (map['is_active'] as bool?) ?? true,
      );
}

/// عضو في طاقم المؤسسة، مع اسمه من جدول profiles.
class InstitutionStaffMember {
  const InstitutionStaffMember({
    required this.profileId,
    required this.fullName,
    this.title,
    this.isActive = true,
  });

  final String profileId;
  final String fullName;
  final String? title;
  final bool isActive;

  factory InstitutionStaffMember.fromMap(Map<String, dynamic> map) {
    final profile = map['profile'];
    return InstitutionStaffMember(
      profileId: map['profile_id'] as String,
      fullName: profile is Map ? ((profile['full_name'] as String?) ?? '') : '',
      title: map['title'] as String?,
      isActive: (map['is_active'] as bool?) ?? true,
    );
  }
}

/// وردية لعضو من الطاقم.
class InstitutionShift {
  const InstitutionShift({
    required this.id,
    required this.profileId,
    required this.startsAt,
    required this.endsAt,
    this.fullName,
    this.note,
    this.isCancelled = false,
  });

  final String id;
  final String profileId;
  final String? fullName;
  final DateTime startsAt;
  final DateTime endsAt;
  final String? note;
  final bool isCancelled;

  factory InstitutionShift.fromMap(Map<String, dynamic> map) {
    final profile = map['profile'];
    return InstitutionShift(
      id: map['id'] as String,
      profileId: map['profile_id'] as String,
      fullName: profile is Map ? profile['full_name'] as String? : null,
      startsAt: DateTime.parse(map['starts_at'] as String).toLocal(),
      endsAt: DateTime.parse(map['ends_at'] as String).toLocal(),
      note: map['note'] as String?,
      isCancelled: (map['is_cancelled'] as bool?) ?? false,
    );
  }
}

/// طلب خدمة أرسله مريض إلى المؤسسة.
class ServiceRequestItem {
  const ServiceRequestItem({
    required this.id,
    required this.status,
    required this.createdAt,
    this.patientName,
    this.serviceName,
    this.notes,
    this.preferredAt,
    this.assignedProviderId,
  });

  final String id;
  final String status;
  final DateTime createdAt;
  final String? patientName;
  final String? serviceName;
  final String? notes;
  final DateTime? preferredAt;
  final String? assignedProviderId;

  factory ServiceRequestItem.fromMap(Map<String, dynamic> map) {
    final patient = map['patient'];
    final service = map['service'];
    return ServiceRequestItem(
      id: map['id'] as String,
      status: (map['status'] as String?) ?? 'new',
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
      patientName: patient is Map ? patient['full_name'] as String? : null,
      serviceName: service is Map ? service['name_ar'] as String? : null,
      notes: map['notes'] as String?,
      preferredAt: DateTime.tryParse(
        (map['preferred_at'] as String?) ?? '',
      )?.toLocal(),
      assignedProviderId: map['assigned_provider_id'] as String?,
    );
  }
}

/// ممرض مسند إلى المؤسسة.
class InstitutionNurse {
  const InstitutionNurse({required this.providerId, required this.displayName});

  final String providerId;
  final String displayName;

  factory InstitutionNurse.fromMap(Map<String, dynamic> map) {
    final provider = map['provider'];
    return InstitutionNurse(
      providerId: map['provider_id'] as String,
      displayName: provider is Map
          ? ((provider['display_name'] as String?) ?? '')
          : '',
    );
  }
}
