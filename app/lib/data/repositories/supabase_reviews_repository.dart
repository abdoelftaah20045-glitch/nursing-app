import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/review.dart';
import 'reviews_repository.dart';

class SupabaseReviewsRepository implements ReviewsRepository {
  SupabaseReviewsRepository(this._client);

  final sb.SupabaseClient _client;

  static const String _select =
      'id, booking_id, provider_id, rating, comment, status, created_at';

  @override
  Future<List<Review>> fetchForPatient(String patientId) async {
    try {
      final rows = await _client
          .from('reviews')
          .select(_select)
          .eq('patient_id', patientId)
          .order('created_at', ascending: false);
      return rows
          .map((row) => Review.fromMap(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } catch (error) {
      throw ReviewsFailure(detail: error.toString());
    }
  }

  @override
  Future<List<Review>> fetchForProvider(
    String providerId, {
    int limit = 20,
  }) async {
    try {
      final rows = await _client
          .from('reviews')
          .select(_select)
          .eq('provider_id', providerId)
          .eq('status', 'published')
          .order('created_at', ascending: false)
          .limit(limit);
      return rows
          .map((row) => Review.fromMap(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } catch (error) {
      throw ReviewsFailure(detail: error.toString());
    }
  }

  @override
  Future<void> create({
    required String bookingId,
    required int rating,
    String? comment,
  }) async {
    try {
      await _client.from('reviews').insert({
        'booking_id': bookingId,
        'rating': rating,
        'comment': comment,
      });
    } catch (error) {
      throw ReviewsFailure(detail: error.toString());
    }
  }
}
