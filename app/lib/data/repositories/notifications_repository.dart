import '../models/app_notification.dart';

class NotificationsFailure implements Exception {
  const NotificationsFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'NotificationsFailure(${detail ?? ''})';
}

abstract class NotificationsRepository {
  Future<List<AppNotification>> fetchForUser(String userId, {int limit = 50});

  Future<void> markRead(String notificationId);
}
