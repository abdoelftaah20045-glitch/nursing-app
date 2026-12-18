import '../models/admin_console.dart';
import '../repositories/admin_console_repository.dart';

/// نسخة العرض: أرقام ومستندات وهمية، وكل قرار يُطبَّق في الذاكرة فقط.
class DemoAdminConsoleRepository implements AdminConsoleRepository {
  DemoAdminConsoleRepository();

  final List<AdminPendingDocument> _documents = [
    AdminPendingDocument(
      id: 'doc-1',
      ownerName: 'أمل حسن',
      documentType: 'nursing_license',
      createdAt: DateTime.utc(2026, 12, 17, 9, 30),
    ),
    AdminPendingDocument(
      id: 'doc-2',
      ownerName: 'سارة منير',
      documentType: 'national_id',
      createdAt: DateTime.utc(2026, 12, 16, 18, 5),
    ),
  ];

  final List<AdminProviderRow> _providers = [
    const AdminProviderRow(
      id: 'p1',
      displayName: 'أمل حسن',
      kind: 'nurse',
      status: 'pending_review',
    ),
    const AdminProviderRow(
      id: 'p2',
      displayName: 'سارة منير',
      kind: 'nurse',
      status: 'approved',
    ),
    const AdminProviderRow(
      id: 'p3',
      displayName: 'هدى فتحي',
      kind: 'nurse',
      status: 'suspended',
    ),
  ];

  @override
  Future<AdminOverview> fetchOverview() async => AdminOverview(
    providersTotal: _providers.length,
    providersApproved: _providers.where((p) => p.status == 'approved').length,
    providersPending: _providers
        .where((p) => p.status == 'pending_review')
        .length,
    providersSuspended: _providers.where((p) => p.status == 'suspended').length,
    institutionsTotal: 4,
    institutionsPending: 1,
    documentsPending: _documents.length,
    bookingsTotal: 128,
    bookingsCompleted: 96,
    bookingsEndedEarly: 12,
    gmvMinor: 128 * 25000,
    platformRevenueMinor: 128 * 2500,
    ticketsOpen: 3,
  );

  @override
  Future<List<AdminPendingDocument>> fetchPendingDocuments() async =>
      List.unmodifiable(_documents);

  @override
  Future<List<AdminProviderRow>> fetchProviders({String? status}) async =>
      List.unmodifiable(
        status == null
            ? _providers
            : _providers.where((p) => p.status == status),
      );

  @override
  Future<void> reviewDocument({
    required String documentId,
    required String decision,
    String? note,
  }) async {
    _documents.removeWhere((d) => d.id == documentId);
  }

  @override
  Future<void> setProviderStatus({
    required String providerId,
    required String status,
    String? reason,
  }) async {
    final index = _providers.indexWhere((p) => p.id == providerId);
    if (index == -1) return;
    final current = _providers[index];
    _providers[index] = AdminProviderRow(
      id: current.id,
      displayName: current.displayName,
      kind: current.kind,
      status: status,
    );
  }

  @override
  Future<List<AdminDailyRevenue>> fetchDailyRevenue() async => [
    AdminDailyRevenue(
      day: DateTime.utc(2026, 12, 18),
      bookings: 12,
      completed: 9,
      gmvMinor: 300000,
      revenueMinor: 30000,
    ),
    AdminDailyRevenue(
      day: DateTime.utc(2026, 12, 17),
      bookings: 8,
      completed: 7,
      gmvMinor: 200000,
      revenueMinor: 20000,
    ),
  ];

  final List<AdminBookingRow> _bookings = [
    AdminBookingRow(
      id: 'bk-1001',
      status: 'completed',
      scheduledStart: DateTime.utc(2026, 12, 18, 10, 0),
      patientName: 'منى عبد الرحمن',
      providerName: 'أمل حسن',
      totalMinor: 25000,
    ),
    AdminBookingRow(
      id: 'bk-1002',
      status: 'confirmed',
      scheduledStart: DateTime.utc(2026, 12, 19, 12, 30),
      patientName: 'سامي فؤاد',
      providerName: 'سارة منير',
      totalMinor: 32000,
    ),
    AdminBookingRow(
      id: 'bk-1003',
      status: 'cancelled',
      scheduledStart: DateTime.utc(2026, 12, 17, 9, 0),
      patientName: 'هدى فتحي',
      providerName: 'أمل حسن',
      totalMinor: 25000,
    ),
  ];

  @override
  Future<List<AdminBookingRow>> fetchBookings({String? status}) async =>
      List.unmodifiable(
        status == null ? _bookings : _bookings.where((b) => b.status == status),
      );

  final List<AdminTicketRow> _tickets = [
    AdminTicketRow(
      id: 't1',
      subject: 'الحجز اتأخر',
      category: 'booking',
      status: 'open',
      openedByName: 'منى عبد الرحمن',
      createdAt: DateTime.utc(2026, 12, 18, 8, 15),
    ),
  ];

  @override
  Future<List<AdminTicketRow>> fetchTickets({String? status}) async =>
      List.unmodifiable(
        status == null ? _tickets : _tickets.where((t) => t.status == status),
      );

  @override
  Future<void> replyToTicket({
    required String ticketId,
    required String body,
    bool internal = false,
  }) async {}

  @override
  Future<void> updateTicket({
    required String ticketId,
    required String status,
  }) async {
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index == -1) return;
    final current = _tickets[index];
    _tickets[index] = AdminTicketRow(
      id: current.id,
      subject: current.subject,
      category: current.category,
      status: status,
      openedByName: current.openedByName,
      createdAt: current.createdAt,
    );
  }

  final List<AdminInstitutionRow> _institutions = [
    const AdminInstitutionRow(
      id: 'i1',
      name: 'وكالة رعاية الإسكندرية',
      type: 'agency',
      status: 'pending',
    ),
    const AdminInstitutionRow(
      id: 'i2',
      name: 'مستشفى النيل',
      type: 'hospital',
      status: 'active',
    ),
  ];

  @override
  Future<List<AdminInstitutionRow>> fetchInstitutions({String? status}) async =>
      List.unmodifiable(
        status == null
            ? _institutions
            : _institutions.where((i) => i.status == status),
      );

  @override
  Future<void> setInstitutionStatus({
    required String institutionId,
    required String status,
    String? reason,
  }) async {
    final index = _institutions.indexWhere((i) => i.id == institutionId);
    if (index == -1) return;
    final current = _institutions[index];
    _institutions[index] = AdminInstitutionRow(
      id: current.id,
      name: current.name,
      type: current.type,
      status: status,
    );
  }
}
