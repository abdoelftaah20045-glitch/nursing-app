import 'package:nursing_app/data/models/booking_summary.dart';
import 'package:nursing_app/data/models/institution.dart';
import 'package:nursing_app/data/repositories/institution_repository.dart';

class FakeInstitutionRepository implements InstitutionRepository {
  FakeInstitutionRepository({
    this.institution,
    List<InstitutionBranch>? branches,
    List<InstitutionStaffMember>? staff,
    List<InstitutionShift>? shifts,
    List<InstitutionNurse>? nurses,
    List<ServiceRequestItem>? requests,
    List<BookingSummary>? bookings,
  }) : branches = List<InstitutionBranch>.of(branches ?? const []),
       staff = List<InstitutionStaffMember>.of(staff ?? const []),
       shifts = List<InstitutionShift>.of(shifts ?? const []),
       nurses = List<InstitutionNurse>.of(nurses ?? const []),
       requests = List<ServiceRequestItem>.of(requests ?? const []),
       bookings = List<BookingSummary>.of(bookings ?? const []);

  Institution? institution;
  final List<InstitutionBranch> branches;
  final List<InstitutionStaffMember> staff;
  final List<InstitutionShift> shifts;
  final List<InstitutionNurse> nurses;
  final List<ServiceRequestItem> requests;
  final List<BookingSummary> bookings;
  final List<Map<String, String>> registrations = <Map<String, String>>[];
  final List<({String bookingId, String? profileId})> assignments =
      <({String bookingId, String? profileId})>[];
  bool fail = false;

  @override
  Future<String> register({
    required String name,
    required String type,
    String? contactEmail,
    String? contactPhone,
    String? addressLine,
    String? city,
  }) async {
    if (fail) throw const InstitutionFailure();
    registrations.add({'name': name, 'type': type, 'city': city ?? ''});
    institution = Institution(
      id: 'inst-1',
      name: name,
      type: type,
      status: 'pending',
      contactEmail: contactEmail,
      contactPhone: contactPhone,
      addressLine: addressLine,
      city: city,
    );
    return 'inst-1';
  }

  @override
  Future<Institution?> fetchMine(String profileId) async {
    if (fail) throw const InstitutionFailure();
    return institution;
  }

  @override
  Future<void> updateProfile({
    required String institutionId,
    required String name,
    String? contactEmail,
    String? contactPhone,
    String? addressLine,
    String? city,
  }) async {
    if (fail) throw const InstitutionFailure();
    institution = Institution(
      id: institutionId,
      name: name,
      type: institution?.type ?? 'agency',
      status: institution?.status ?? 'pending',
      contactEmail: contactEmail,
      contactPhone: contactPhone,
      addressLine: addressLine,
      city: city,
    );
  }

  @override
  Future<List<InstitutionBranch>> fetchBranches(String institutionId) async {
    if (fail) throw const InstitutionFailure();
    return List<InstitutionBranch>.unmodifiable(branches);
  }

  @override
  Future<void> addBranch({
    required String institutionId,
    required String name,
    String? city,
    String? addressLine,
    String? phone,
  }) async {
    if (fail) throw const InstitutionFailure();
    branches.add(
      InstitutionBranch(
        id: 'branch-${branches.length + 1}',
        name: name,
        city: city,
        addressLine: addressLine,
        phone: phone,
      ),
    );
  }

  @override
  Future<void> deleteBranch(String branchId) async {
    if (fail) throw const InstitutionFailure();
    branches.removeWhere((branch) => branch.id == branchId);
  }

  @override
  Future<List<InstitutionStaffMember>> fetchStaff(String institutionId) async {
    if (fail) throw const InstitutionFailure();
    return List<InstitutionStaffMember>.unmodifiable(staff);
  }

  @override
  Future<void> addStaff({
    required String institutionId,
    required String email,
    required String role,
    String? title,
  }) async {
    if (fail) throw const InstitutionFailure();
    staff.add(
      InstitutionStaffMember(
        profileId: 'profile-${staff.length + 1}',
        fullName: email,
        title: title,
      ),
    );
  }

  @override
  Future<void> removeStaff({
    required String institutionId,
    required String profileId,
  }) async {
    if (fail) throw const InstitutionFailure();
    staff.removeWhere((member) => member.profileId == profileId);
  }

  @override
  Future<List<InstitutionShift>> fetchShifts(String institutionId) async {
    if (fail) throw const InstitutionFailure();
    return List<InstitutionShift>.unmodifiable(shifts);
  }

  @override
  Future<void> addShift({
    required String institutionId,
    required String profileId,
    required DateTime startsAt,
    required DateTime endsAt,
    String? note,
  }) async {
    if (fail) throw const InstitutionFailure();
    shifts.add(
      InstitutionShift(
        id: 'shift-${shifts.length + 1}',
        profileId: profileId,
        startsAt: startsAt,
        endsAt: endsAt,
        note: note,
      ),
    );
  }

  @override
  Future<void> cancelShift(String shiftId) async {
    if (fail) throw const InstitutionFailure();
    final index = shifts.indexWhere((shift) => shift.id == shiftId);
    if (index == -1) return;
    final shift = shifts[index];
    shifts[index] = InstitutionShift(
      id: shift.id,
      profileId: shift.profileId,
      startsAt: shift.startsAt,
      endsAt: shift.endsAt,
      fullName: shift.fullName,
      note: shift.note,
      isCancelled: true,
    );
  }

  @override
  Future<List<InstitutionNurse>> fetchNurses(String institutionId) async {
    if (fail) throw const InstitutionFailure();
    return List<InstitutionNurse>.unmodifiable(nurses);
  }

  @override
  Future<List<ServiceRequestItem>> fetchRequests(String institutionId) async {
    if (fail) throw const InstitutionFailure();
    return List<ServiceRequestItem>.unmodifiable(requests);
  }

  @override
  Future<void> assignRequest({
    required String requestId,
    required String providerId,
  }) async {
    if (fail) throw const InstitutionFailure();
    final index = requests.indexWhere((request) => request.id == requestId);
    if (index == -1) return;
    final request = requests[index];
    requests[index] = ServiceRequestItem(
      id: request.id,
      status: 'assigned',
      createdAt: request.createdAt,
      patientName: request.patientName,
      serviceName: request.serviceName,
      notes: request.notes,
      preferredAt: request.preferredAt,
      assignedProviderId: providerId,
    );
  }

  @override
  Future<List<BookingSummary>> fetchBookings(String institutionId) async {
    if (fail) throw const InstitutionFailure();
    return List<BookingSummary>.unmodifiable(bookings);
  }

  @override
  Future<void> assignBookingStaff({
    required String bookingId,
    String? profileId,
  }) async {
    if (fail) throw const InstitutionFailure();
    assignments.add((bookingId: bookingId, profileId: profileId));
    final index = bookings.indexWhere((booking) => booking.id == bookingId);
    if (index == -1) return;
    final member = staff
        .where((item) => item.profileId == profileId)
        .firstOrNull;
    bookings[index] = bookings[index].copyWith(
      assignedStaffProfileId: profileId,
      assignedStaffName: member?.fullName,
    );
  }
}
