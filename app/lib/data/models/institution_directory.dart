/// صف من دليل المؤسسات العام: بيانات عامة فقط للمؤسسة المعتمدة.
class DirectoryInstitution {
  const DirectoryInstitution({
    required this.id,
    required this.name,
    required this.type,
    this.city,
    this.addressLine,
    this.branchesCount = 0,
    this.nursesCount = 0,
    this.servicesCount = 0,
  });

  final String id;
  final String name;
  final String type;
  final String? city;
  final String? addressLine;
  final int branchesCount;
  final int nursesCount;
  final int servicesCount;

  bool get isAgency => type == 'agency';

  factory DirectoryInstitution.fromMap(Map<String, dynamic> map) =>
      DirectoryInstitution(
        id: map['id'] as String,
        name: (map['name'] as String?) ?? '',
        type: (map['type'] as String?) ?? 'agency',
        city: map['city'] as String?,
        addressLine: map['address_line'] as String?,
        branchesCount: (map['branches_count'] as num?)?.toInt() ?? 0,
        nursesCount: (map['nurses_count'] as num?)?.toInt() ?? 0,
        servicesCount: (map['services_count'] as num?)?.toInt() ?? 0,
      );
}

/// طلب خدمة أرسله المريض إلى مؤسسة، كما يراه هو.
class PatientServiceRequest {
  const PatientServiceRequest({
    required this.id,
    required this.status,
    required this.createdAt,
    this.institutionName,
    this.serviceName,
    this.notes,
  });

  final String id;
  final String status;
  final DateTime createdAt;
  final String? institutionName;
  final String? serviceName;
  final String? notes;

  factory PatientServiceRequest.fromMap(Map<String, dynamic> map) {
    final institution = map['institution'];
    final service = map['service'];
    return PatientServiceRequest(
      id: map['id'] as String,
      status: (map['status'] as String?) ?? 'new',
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
      institutionName: institution is Map
          ? institution['name'] as String?
          : null,
      serviceName: service is Map ? service['name_ar'] as String? : null,
      notes: map['notes'] as String?,
    );
  }
}
