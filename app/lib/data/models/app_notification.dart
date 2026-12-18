/// صف من public.notifications.
/// لا نص حر هنا: مفتاح ترجمة ومعاملات، فيُبنى النص بلغة المستخدم.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.category,
    required this.titleKey,
    required this.createdAt,
    this.readAt,
    this.bookingId,
    this.params = const <String, dynamic>{},
  });

  final String id;
  final String category;
  final String titleKey;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? bookingId;
  final Map<String, dynamic> params;

  bool get isRead => readAt != null;

  factory AppNotification.fromMap(Map<String, dynamic> map) => AppNotification(
    id: map['id'] as String,
    category: (map['category'] as String?) ?? '',
    titleKey: (map['title_key'] as String?) ?? '',
    createdAt:
        DateTime.tryParse((map['created_at'] as String?) ?? '')?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0),
    readAt: DateTime.tryParse((map['read_at'] as String?) ?? '')?.toLocal(),
    bookingId: map['booking_id'] as String?,
    params:
        (map['body_params'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{},
  );
}
