import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/nurse_public_profile.dart';
import 'public_profile_repository.dart';

/// يقرأ ما يظهر للمريض فقط: الاسم والنبذة والاعتماد والتقييمات والخدمات
/// ومنطقة العمل التقريبية. لا عنوان سكن ولا إحداثيات ولا أرقام تواصل.
class SupabasePublicProfileRepository implements PublicProfileRepository {
  SupabasePublicProfileRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<NursePublicProfile?> fetch(String providerId) async {
    try {
      final provider = await _client
          .from('providers')
          .select(
            'id, display_name, headline, avatar_path, status, '
            'nurse_profiles(years_experience, about, verification_status)',
          )
          .eq('id', providerId)
          .maybeSingle();
      if (provider == null) return null;

      final nurse = provider['nurse_profiles'];
      final nurseMap = nurse is List && nurse.isNotEmpty
          ? nurse.first as Map
          : (nurse is Map ? nurse : const <String, dynamic>{});

      final credentials = await _client
          .from('nurse_credentials')
          .select('title, issuer, issued_on, verification_status')
          .eq('provider_id', providerId);

      final services = await _client
          .from('provider_services')
          .select(
            'id, service:services(name_ar, name_en), '
            'provider_pricing(amount_minor, currency, effective_to)',
          )
          .eq('provider_id', providerId)
          .eq('is_active', true)
          .eq('approval_status', 'approved');

      final area = await _client
          .from('nurse_service_areas')
          .select('governorate, city, neighborhoods')
          .eq('provider_id', providerId)
          .maybeSingle();

      final reviews = await _client
          .from('reviews')
          .select('rating, comment, created_at, patient:profiles(full_name)')
          .eq('provider_id', providerId)
          .eq('status', 'published')
          .order('created_at', ascending: false)
          .limit(5);

      final allReviews = await _client
          .from('reviews')
          .select('rating')
          .eq('provider_id', providerId)
          .eq('status', 'published');
      final ratings = allReviews
          .map((row) => (row['rating'] as num?)?.toDouble() ?? 0)
          .toList(growable: false);
      final average = ratings.isEmpty
          ? 0.0
          : ratings.reduce((a, b) => a + b) / ratings.length;

      final completed = await _client
          .from('bookings')
          .select('id')
          .eq('provider_id', providerId)
          .eq('status', 'completed');

      return NursePublicProfile(
        providerId: providerId,
        name: (provider['display_name'] as String?) ?? '',
        headline: provider['headline'] as String?,
        about: nurseMap['about'] as String?,
        isVerified: nurseMap['verification_status'] == 'verified',
        rating: average,
        reviewsCount: ratings.length,
        yearsExperience: (nurseMap['years_experience'] as num?)?.toInt() ?? 0,
        completedVisits: completed.length,
        avatarPath: provider['avatar_path'] as String?,
        credentials: [
          for (final row in credentials)
            PublicCredential(
              title: (row['title'] as String?) ?? '',
              issuer: row['issuer'] as String?,
              year: DateTime.tryParse(
                (row['issued_on'] as String?) ?? '',
              )?.year,
              verified: row['verification_status'] == 'verified',
            ),
        ],
        services: [
          for (final row in services)
            PublicService(
              providerServiceId: row['id'] as String,
              name: _serviceName(row['service']),
              priceMinor: _priceOf(row['provider_pricing']),
              currency: _currencyOf(row['provider_pricing']),
            ),
        ],
        area: area == null
            ? null
            : PublicServiceArea(
                governorate: (area['governorate'] as String?) ?? '',
                city: (area['city'] as String?) ?? '',
                neighborhoods: ((area['neighborhoods'] as List?) ?? const [])
                    .map((item) => item.toString())
                    .toList(growable: false),
              ),
        reviews: [
          for (final row in reviews)
            PublicReview(
              authorName: _shortName(row['patient']),
              rating: (row['rating'] as num?)?.toInt() ?? 0,
              comment: row['comment'] as String?,
              createdAt: DateTime.tryParse(
                (row['created_at'] as String?) ?? '',
              ),
            ),
        ],
      );
    } catch (error) {
      throw PublicProfileFailure(detail: error.toString());
    }
  }

  String _serviceName(Object? service) {
    if (service is! Map) return '';
    return (service['name_ar'] as String?) ??
        (service['name_en'] as String?) ??
        '';
  }

  Map<String, dynamic>? _activePrice(Object? pricing) {
    if (pricing is! List) return pricing is Map ? Map.from(pricing) : null;
    for (final row in pricing) {
      if (row is Map && row['effective_to'] == null) {
        return Map<String, dynamic>.from(row);
      }
    }
    return null;
  }

  int? _priceOf(Object? pricing) =>
      (_activePrice(pricing)?['amount_minor'] as num?)?.toInt();

  String _currencyOf(Object? pricing) =>
      (_activePrice(pricing)?['currency'] as String?) ?? 'EGP';

  /// اسم مختصر للمراجعة: الاسم الأول فقط.
  String _shortName(Object? patient) {
    final name = patient is Map ? (patient['full_name'] as String?) : null;
    if (name == null || name.trim().isEmpty) return '';
    return name.trim().split(' ').first;
  }
}
