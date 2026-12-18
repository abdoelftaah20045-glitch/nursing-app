import '../models/review.dart';

class ReviewsFailure implements Exception {
  const ReviewsFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'ReviewsFailure(${detail ?? ''})';
}

abstract class ReviewsRepository {
  /// تقييمات المريض على حجوزاته، مفتاحها معرّف الحجز.
  Future<List<Review>> fetchForPatient(String patientId);

  /// التقييمات المنشورة لمقدّم خدمة، الأحدث أولًا.
  Future<List<Review>> fetchForProvider(String providerId, {int limit = 20});

  /// إضافة تقييم لحجز مكتمل. القاعدة ترفض التقييم قبل الاكتمال أو من غير صاحب الحجز.
  Future<void> create({
    required String bookingId,
    required int rating,
    String? comment,
  });
}
