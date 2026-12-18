import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'complaints_repository.dart';

class SupabaseComplaintsRepository implements ComplaintsRepository {
  SupabaseComplaintsRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<void> submit({
    required String subject,
    required String description,
    required ComplaintCategory category,
    String? bookingId,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw const ComplaintsFailure(detail: 'not signed in');
      }
      await _client.from('complaints').insert({
        'opened_by': userId,
        'booking_id': bookingId,
        'category': category.dbValue,
        'subject': subject.trim(),
        'description': description.trim(),
      });
    } on ComplaintsFailure {
      rethrow;
    } catch (error) {
      throw ComplaintsFailure(detail: error.toString());
    }
  }
}
