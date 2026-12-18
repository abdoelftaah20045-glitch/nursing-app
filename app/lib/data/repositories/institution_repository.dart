import '../models/booking_summary.dart';
import '../models/institution.dart';

/// فشل في عملية على بيانات المؤسسة.
class InstitutionFailure implements Exception {
  const InstitutionFailure({this.detail, this.kind});

  final String? detail;

  /// كود مختصر يفهمه التطبيق: not_found, forbidden, email_unknown, last_staff.
  final String? kind;

  @override
  String toString() => 'InstitutionFailure(${kind ?? detail ?? ''})';
}

abstract class InstitutionRepository {
  /// ينشئ مؤسسة بحالة pending ويربط الحساب بها كأول موظف.
  Future<String> register({
    required String name,
    required String type,
    String? contactEmail,
    String? contactPhone,
    String? addressLine,
    String? city,
  });

  /// المؤسسة المرتبطة بالحساب، إن وُجدت.
  Future<Institution?> fetchMine(String profileId);

  Future<void> updateProfile({
    required String institutionId,
    required String name,
    String? contactEmail,
    String? contactPhone,
    String? addressLine,
    String? city,
  });

  Future<List<InstitutionBranch>> fetchBranches(String institutionId);

  Future<void> addBranch({
    required String institutionId,
    required String name,
    String? city,
    String? addressLine,
    String? phone,
  });

  Future<void> deleteBranch(String branchId);

  Future<List<InstitutionStaffMember>> fetchStaff(String institutionId);

  Future<void> addStaff({
    required String institutionId,
    required String email,
    required String role,
    String? title,
  });

  Future<void> removeStaff({
    required String institutionId,
    required String profileId,
  });

  Future<List<InstitutionShift>> fetchShifts(String institutionId);

  Future<void> addShift({
    required String institutionId,
    required String profileId,
    required DateTime startsAt,
    required DateTime endsAt,
    String? note,
  });

  Future<void> cancelShift(String shiftId);

  Future<List<InstitutionNurse>> fetchNurses(String institutionId);

  Future<List<ServiceRequestItem>> fetchRequests(String institutionId);

  Future<void> assignRequest({
    required String requestId,
    required String providerId,
  });

  /// حجوزات المؤسسة كلها (عبر مقدّم خدمة المؤسسة أو ممرضيها).
  Future<List<BookingSummary>> fetchBookings(String institutionId);

  /// إسناد الحجز لموظف من طاقم المؤسسة، أو إلغاء الإسناد بـ null.
  /// قاعدة البيانات ترفض أي ملف ليس موظفًا نشطًا في نفس المؤسسة.
  Future<void> assignBookingStaff({
    required String bookingId,
    String? profileId,
  });
}
