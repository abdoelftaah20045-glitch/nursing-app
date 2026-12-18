import '../models/provider_match.dart';
import '../models/provider_service_offer.dart';

class MatchingFailure implements Exception {
  const MatchingFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'MatchingFailure(${detail ?? ''})';
}

abstract class MatchingRepository {
  /// بحث الممرضين المعتمدين. كل التصفية والترتيب في قاعدة البيانات.
  Future<List<ProviderMatch>> search({
    String? serviceId,
    int? maxPriceMinor,
    double? minRating,
    String? location,
    String? maxBand,
    String? governorate,
    String? city,
    String sort = 'best',
    int limit = 30,
  });

  /// ترتيب ممرضي المؤسسة المناسبين لطلب خدمة (اقتراح فقط، لا إسناد تلقائي).
  /// كل الحساب في قاعدة البيانات: اعتماد وتوفر وتقييم ونطاق مسافة تقريبي.
  Future<List<ProviderMatch>> suggestForRequest(
    String requestId, {
    int limit = 10,
  });

  /// خدمات مقدّم خدمة معيّن بأسعارها السارية — خيارات الحجز.
  Future<List<ProviderServiceOffer>> fetchProviderServices(String providerId);
}
