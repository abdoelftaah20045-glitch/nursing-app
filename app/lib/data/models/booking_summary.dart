/// ملخص حجز للعرض في قوائم المريض والممرض.
class BookingSummary {
  const BookingSummary({
    required this.id,
    required this.bookingNumber,
    required this.status,
    required this.bookingType,
    required this.priceMinor,
    required this.currency,
    this.scheduledStart,
    this.scheduledEnd,
    this.providerName,
    this.serviceName,
    this.providerNetMinor,
    this.assignedStaffProfileId,
    this.assignedStaffName,
  });

  final String id;
  final String bookingNumber;
  final String status;
  final String bookingType;
  final int priceMinor;
  final String currency;
  final DateTime? scheduledStart;
  final DateTime? scheduledEnd;
  final String? providerName;
  final String? serviceName;

  /// صافي مستحق مقدّم الخدمة كما حُفظ في اللقطة المالية.
  final int? providerNetMinor;

  /// موظف المؤسسة المسند إليه متابعة الحجز (يحدده موظف المؤسسة).
  final String? assignedStaffProfileId;
  final String? assignedStaffName;

  BookingSummary copyWith({
    String? assignedStaffProfileId,
    String? assignedStaffName,
  }) => BookingSummary(
    id: id,
    bookingNumber: bookingNumber,
    status: status,
    bookingType: bookingType,
    priceMinor: priceMinor,
    currency: currency,
    scheduledStart: scheduledStart,
    scheduledEnd: scheduledEnd,
    providerName: providerName,
    serviceName: serviceName,
    providerNetMinor: providerNetMinor,
    assignedStaffProfileId:
        assignedStaffProfileId ?? this.assignedStaffProfileId,
    assignedStaffName: assignedStaffName ?? this.assignedStaffName,
  );

  bool get isActive =>
      const {'requested', 'confirmed', 'in_progress'}.contains(status);

  bool get isFinished =>
      const {'completed', 'cancelled', 'declined', 'no_show'}.contains(status);

  static int? _netFromFinancials(Object? financials) {
    final row = financials is List && financials.isNotEmpty
        ? financials.first
        : financials;
    if (row is Map) {
      return (row['provider_net_minor'] as num?)?.toInt();
    }
    return null;
  }

  factory BookingSummary.fromMap(Map<String, dynamic> map) {
    final provider = map['provider'];
    final providerService = map['provider_service'];
    final service = providerService is Map ? providerService['service'] : null;
    final assignedStaff = map['assigned_staff'];

    return BookingSummary(
      id: map['id'] as String,
      bookingNumber: (map['booking_number'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'requested',
      bookingType: (map['booking_type'] as String?) ?? 'scheduled',
      priceMinor: (map['price_minor'] as num?)?.toInt() ?? 0,
      currency: (map['currency'] as String?) ?? 'EGP',
      scheduledStart: DateTime.tryParse(
        (map['scheduled_start'] as String?) ?? '',
      )?.toLocal(),
      scheduledEnd: DateTime.tryParse(
        (map['scheduled_end'] as String?) ?? '',
      )?.toLocal(),
      providerName: provider is Map
          ? provider['display_name'] as String?
          : null,
      providerNetMinor: _netFromFinancials(map['booking_financials']),
      assignedStaffProfileId: map['assigned_staff_profile_id'] as String?,
      assignedStaffName: assignedStaff is Map
          ? assignedStaff['full_name'] as String?
          : null,
      serviceName: service is Map
          ? (service['name_ar'] as String?) ?? (service['name_en'] as String?)
          : null,
    );
  }
}
