import '../models/admin_console.dart';

class AdminConsoleFailure implements Exception {
  const AdminConsoleFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'AdminConsoleFailure(${detail ?? ''})';
}

/// لوحة الأدمن. كل عملية هنا يتحقق منها القاعدة نفسها: الدوال في
/// `sql/39_admin_console.sql` ترفض أي مستخدم ليس super_admin، وتُسجّل
/// العملية في سجل التدقيق. الواجهة ليست خط الدفاع.
abstract class AdminConsoleRepository {
  Future<AdminOverview> fetchOverview();

  Future<List<AdminPendingDocument>> fetchPendingDocuments();

  Future<List<AdminProviderRow>> fetchProviders({String? status});

  /// قرار توثيق: `verified` أو `rejected`. الرفض يتطلب سببًا في القاعدة أيضًا.
  Future<void> reviewDocument({
    required String documentId,
    required String decision,
    String? note,
  });

  Future<void> setProviderStatus({
    required String providerId,
    required String status,
    String? reason,
  });

  Future<List<AdminInstitutionRow>> fetchInstitutions({String? status});

  Future<List<AdminBookingRow>> fetchBookings({String? status});

  /// إيراد كل يوم في آخر ٣٠ يومًا (من عرض `admin_daily_bookings`).
  Future<List<AdminDailyRevenue>> fetchDailyRevenue();

  Future<List<AdminTicketRow>> fetchTickets({String? status});

  /// رد على تذكرة. `internal` تعني ملاحظة داخلية لا يراها صاحب التذكرة.
  Future<void> replyToTicket({
    required String ticketId,
    required String body,
    bool internal = false,
  });

  Future<void> updateTicket({required String ticketId, required String status});

  Future<void> setInstitutionStatus({
    required String institutionId,
    required String status,
    String? reason,
  });
}
