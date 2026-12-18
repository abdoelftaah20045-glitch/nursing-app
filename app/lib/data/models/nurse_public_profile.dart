/// بروفايل الممرض كما يراه المريض: بيانات عامة فقط، بلا عنوان دقيق ولا إحداثيات.
class NursePublicProfile {
  const NursePublicProfile({
    required this.providerId,
    required this.name,
    this.headline,
    this.about,
    this.isVerified = false,
    this.rating = 0,
    this.reviewsCount = 0,
    this.yearsExperience = 0,
    this.completedVisits = 0,
    this.responseMinutes,
    this.avatarPath,
    this.credentials = const <PublicCredential>[],
    this.services = const <PublicService>[],
    this.area,
    this.reviews = const <PublicReview>[],
  });

  final String providerId;
  final String name;
  final String? headline;
  final String? about;
  final bool isVerified;
  final double rating;
  final int reviewsCount;
  final int yearsExperience;
  final int completedVisits;

  /// متوسط وقت الاستجابة بالدقائق، إن توفّر.
  final int? responseMinutes;
  final String? avatarPath;
  final List<PublicCredential> credentials;
  final List<PublicService> services;
  final PublicServiceArea? area;
  final List<PublicReview> reviews;
}

/// شهادة أو دورة أضافها الممرض، بحالة التحقق.
class PublicCredential {
  const PublicCredential({
    required this.title,
    this.issuer,
    this.year,
    this.verified = false,
  });

  final String title;
  final String? issuer;
  final int? year;
  final bool verified;
}

/// خدمة يقدّمها الممرض بسعرها الساري.
class PublicService {
  const PublicService({
    required this.providerServiceId,
    required this.name,
    this.priceMinor,
    this.currency = 'EGP',
  });

  final String providerServiceId;
  final String name;
  final int? priceMinor;
  final String currency;
}

/// منطقة عمل عامة: محافظة ومدينة وأحياء — ليست عنوان سكن.
class PublicServiceArea {
  const PublicServiceArea({
    required this.governorate,
    required this.city,
    this.neighborhoods = const <String>[],
  });

  final String governorate;
  final String city;
  final List<String> neighborhoods;
}

/// مراجعة مريض: اسم مختصر ونجوم وتعليق وتاريخ.
class PublicReview {
  const PublicReview({
    required this.authorName,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  final String authorName;
  final int rating;
  final String? comment;
  final DateTime? createdAt;
}
