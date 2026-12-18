/// تقييم مريض لزيارة مكتملة. صف واحد لكل حجز (unique booking_id).
class Review {
  const Review({
    required this.id,
    required this.bookingId,
    required this.providerId,
    required this.rating,
    this.comment,
    this.status = 'published',
    this.createdAt,
  });

  final String id;
  final String bookingId;
  final String providerId;
  final int rating;
  final String? comment;
  final String status;
  final DateTime? createdAt;

  factory Review.fromMap(Map<String, dynamic> map) => Review(
    id: map['id'] as String,
    bookingId: map['booking_id'] as String,
    providerId: map['provider_id'] as String,
    rating: (map['rating'] as num?)?.toInt() ?? 0,
    comment: map['comment'] as String?,
    status: (map['status'] as String?) ?? 'published',
    createdAt: DateTime.tryParse((map['created_at'] as String?) ?? ''),
  );
}
