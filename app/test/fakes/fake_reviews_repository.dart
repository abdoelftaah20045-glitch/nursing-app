import 'package:nursing_app/data/models/review.dart';
import 'package:nursing_app/data/repositories/reviews_repository.dart';

class FakeReviewsRepository implements ReviewsRepository {
  FakeReviewsRepository({List<Review>? reviews})
    : reviews = List<Review>.of(reviews ?? const <Review>[]);

  final List<Review> reviews;
  bool fail = false;

  @override
  Future<List<Review>> fetchForPatient(String patientId) async {
    if (fail) throw const ReviewsFailure();
    return List<Review>.unmodifiable(reviews);
  }

  @override
  Future<List<Review>> fetchForProvider(
    String providerId, {
    int limit = 20,
  }) async {
    if (fail) throw const ReviewsFailure();
    return List<Review>.unmodifiable(
      reviews.where((review) => review.providerId == providerId),
    );
  }

  @override
  Future<void> create({
    required String bookingId,
    required int rating,
    String? comment,
  }) async {
    if (fail) throw const ReviewsFailure();
    reviews.add(
      Review(
        id: 'review-${reviews.length + 1}',
        bookingId: bookingId,
        providerId: 'provider-1',
        rating: rating,
        comment: comment,
        createdAt: DateTime(2026, 12, 18),
      ),
    );
  }
}
