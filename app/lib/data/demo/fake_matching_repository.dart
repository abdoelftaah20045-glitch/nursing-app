import 'package:nursing_app/data/models/provider_match.dart';
import 'package:nursing_app/data/models/provider_service_offer.dart';
import 'package:nursing_app/data/repositories/matching_repository.dart';

class FakeMatchingRepository implements MatchingRepository {
  FakeMatchingRepository({
    List<ProviderMatch>? matches,
    List<ProviderServiceOffer>? offers,
  }) : matches = matches ?? <ProviderMatch>[],
       offers = offers ?? <ProviderServiceOffer>[];

  final List<ProviderMatch> matches;
  final List<ProviderServiceOffer> offers;
  String? lastSort;
  String? lastServiceId;
  String? lastRequestId;
  bool fail = false;

  @override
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
  }) async {
    if (fail) throw const MatchingFailure();
    lastSort = sort;
    lastServiceId = serviceId;
    final filtered = matches.where((match) {
      if (maxPriceMinor != null &&
          match.priceMinor != null &&
          match.priceMinor! > maxPriceMinor) {
        return false;
      }
      if (minRating != null && match.rating < minRating) return false;
      return true;
    }).toList();
    if (sort == 'price') {
      filtered.sort(
        (a, b) => (a.priceMinor ?? 1 << 30).compareTo(b.priceMinor ?? 1 << 30),
      );
    } else if (sort == 'rating') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return List<ProviderMatch>.unmodifiable(filtered);
  }

  @override
  Future<List<ProviderMatch>> suggestForRequest(
    String requestId, {
    int limit = 10,
  }) async {
    if (fail) throw const MatchingFailure();
    lastRequestId = requestId;
    return List<ProviderMatch>.unmodifiable(matches.take(limit));
  }

  @override
  Future<List<ProviderServiceOffer>> fetchProviderServices(
    String providerId,
  ) async {
    if (fail) throw const MatchingFailure();
    return List<ProviderServiceOffer>.unmodifiable(offers);
  }
}
