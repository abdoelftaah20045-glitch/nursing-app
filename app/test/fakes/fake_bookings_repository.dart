import 'package:nursing_app/data/models/booking_summary.dart';
import 'package:nursing_app/data/repositories/bookings_repository.dart';

class FakeBookingsRepository implements BookingsRepository {
  FakeBookingsRepository({List<BookingSummary>? bookings})
    : bookings = bookings ?? <BookingSummary>[];

  final List<BookingSummary> bookings;
  final List<(String, String)> statusUpdates = <(String, String)>[];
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
}
