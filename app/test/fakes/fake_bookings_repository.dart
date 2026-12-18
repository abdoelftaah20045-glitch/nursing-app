import 'package:nursing_app/data/models/booking_summary.dart';
import 'package:nursing_app/data/models/provider_contact.dart';
import 'package:nursing_app/data/repositories/bookings_repository.dart';

class FakeBookingsRepository implements BookingsRepository {
  FakeBookingsRepository({List<BookingSummary>? bookings})
    : bookings = bookings ?? <BookingSummary>[];

  final List<BookingSummary> bookings;
  final List<(String, String)> statusUpdates = <(String, String)>[];
  final List<Map<String, Object?>> created = <Map<String, Object?>>[];
  ProviderContact? contact;
  bool fail = false;

  @override
  Future<List<BookingSummary>> fetchForPatient(String patientId) async {
    if (fail) throw const BookingsFailure();
    return List<BookingSummary>.unmodifiable(bookings);
  }

  @override
  Future<void> updateStatus(String bookingId, String status) async {
    if (fail) throw const BookingsFailure();
    statusUpdates.add((bookingId, status));
  }

  @override
  Future<List<BookingSummary>> fetchForProvider(String providerId) async {
    if (fail) throw const BookingsFailure();
    return List<BookingSummary>.unmodifiable(bookings);
  }

  @override
  Future<String> create({
    required String providerId,
    required String providerServiceId,
    required DateTime scheduledStart,
    String? patientAddressLine,
    String? notes,
    String bookingType = 'scheduled',
  }) async {
    if (fail) throw const BookingsFailure();
    created.add({
      'provider_id': providerId,
      'provider_service_id': providerServiceId,
      'scheduled_start': scheduledStart,
      'patient_address_line': patientAddressLine,
      'notes': notes,
      'booking_type': bookingType,
    });
    return 'booking-new-${created.length}';
  }

  @override
  Future<ProviderContact?> fetchProviderContact(String bookingId) async {
    if (fail) throw const BookingsFailure();
    return contact;
  }
}
