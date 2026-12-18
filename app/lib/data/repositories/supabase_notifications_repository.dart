import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/app_notification.dart';
import 'notifications_repository.dart';

class SupabaseNotificationsRepository implements NotificationsRepository {
  SupabaseNotificationsRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<List<AppNotification>> fetchForUser(
    String userId, {
    int limit = 50,
  }) async {
    try {
      final rows = await _client
          .from('notifications')
          .select()
          .eq('profile_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);
      return rows
          .map((row) => AppNotification.fromMap(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } catch (error) {
      throw NotificationsFailure(detail: error.toString());
    }
  }

  @override
  Future<void> markRead(String notificationId) async {
    try {
      await _client
          .from('notifications')
          .update({'read_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', notificationId)
          .isFilter('read_at', null);
    } catch (error) {
      throw NotificationsFailure(detail: error.toString());
    }
  }
}
