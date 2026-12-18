/// نتيجة بحث أو مطابقة لمقدّم خدمة، مع أسباب المطابقة.
class ProviderMatch {
  const ProviderMatch({
    required this.providerId,
    required this.displayName,
    this.headline,
    this.priceMinor,
    this.currency = 'EGP',
    this.rating = 0,
    this.reviewsCount = 0,
    this.distanceBand,
    this.isVerified = false,
    this.hasAvailability = false,
    this.matchScore = 0,
    this.matchReasons = const <String>[],
  });

  final String providerId;
  final String displayName;
  final String? headline;
  final int? priceMinor;
  final String currency;
  final double rating;
  final int reviewsCount;

  /// نطاق تقريبي فقط: 0-2 أو 2-5 أو 5-10 أو 10+ كم. لا رقم دقيق ولا إحداثيات.
  final String? distanceBand;
  final bool isVerified;
  final bool hasAvailability;
  final double matchScore;

  /// أكواد أسباب المطابقة كما تُرجعها قاعدة البيانات: verified, has_availability,
  /// rated, nearby, has_price.
  final List<String> matchReasons;

  factory ProviderMatch.fromMap(Map<String, dynamic> map) => ProviderMatch(
    providerId: map['provider_id'] as String,
    displayName: (map['display_name'] as String?) ?? '',
    headline: map['headline'] as String?,
    priceMinor: (map['price_minor'] as num?)?.toInt(),
    currency: (map['currency'] as String?) ?? 'EGP',
    rating: (map['rating'] as num?)?.toDouble() ?? 0,
    reviewsCount: (map['reviews_count'] as num?)?.toInt() ?? 0,
    distanceBand: map['distance_band'] as String?,
    isVerified: (map['is_verified'] as bool?) ?? false,
    hasAvailability: (map['has_availability'] as bool?) ?? false,
    matchScore: (map['match_score'] as num?)?.toDouble() ?? 0,
    matchReasons:
        (map['match_reasons'] as List?)?.cast<String>() ?? const <String>[],
  );
}
