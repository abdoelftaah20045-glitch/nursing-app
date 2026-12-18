import '../models/booking_summary.dart';

class BookingsFailure implements Exception {
  const BookingsFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'BookingsFailure(${detail ?? ''})';
}

abstract class BookingsRepository {
  /// حجوزات المريض، الأحدث موعدًا أولًا.
  Future<List<BookingSummary>> fetchForPatient(String patientId);

  /// الحجوزات الموجهة لمقدّم خدمة (للممرض أو المؤسسة).
  Future<List<BookingSummary>> fetchForProvider(String providerId);

  /// تغيير حالة حجز. القاعدة في قاعدة البيانات ترفض أي انتقال غير مسموح.
  Future<void> updateStatus(String bookingId, String status);

  /// إنشاء طلب حجز للمريض الحالي. السعر والعمولة يحسبهما السيرفر، لا التطبيق.
  Future<String> create({
    required String providerId,
    required String providerServiceId,
    required DateTime scheduledStart,
    String? patientAddressLine,
    String? notes,
    String bookingType = 'scheduled',
  });
}
