import '../models/provider_match.dart';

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
    double? latitude,
    double? longitude,
    double? maxDistanceKm,
    String sort = 'best',
    int limit = 30,
  });
}
