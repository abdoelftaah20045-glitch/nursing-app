import 'package:nursing_app/data/models/app_notification.dart';
import 'package:nursing_app/data/repositories/notifications_repository.dart';

class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository({List<AppNotification>? items})
    : items = items ?? <AppNotification>[];

  final List<AppNotification> items;
  final List<String> markedRead = <String>[];
  bool fail = false;

  @override
  Future<List<AppNotification>> fetchForUser(
    String userId, {
    int limit = 50,
  }) async {
    if (fail) throw const NotificationsFailure();
    return List<AppNotification>.unmodifiable(items);
  }

  @override
  Future<void> markRead(String notificationId) async {
    if (fail) throw const NotificationsFailure();
    markedRead.add(notificationId);
  }
}
