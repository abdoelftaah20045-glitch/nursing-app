import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/provider_match.dart';
import 'matching_repository.dart';

class SupabaseMatchingRepository implements MatchingRepository {
  SupabaseMatchingRepository(this._client);

  final sb.SupabaseClient _client;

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
    try {
      final rows = await _client.rpc(
        'search_providers',
        params: {
          'p_service': serviceId,
          'p_max_price_minor': maxPriceMinor,
          'p_min_rating': minRating,
          'p_location': location,
          'p_max_band': maxBand,
          'p_governorate': governorate,
          'p_city': city,
          'p_sort': sort,
          'p_limit': limit,
        },
      );
      return (rows as List)
          .map(
            (row) =>
                ProviderMatch.fromMap(Map<String, dynamic>.from(row as Map)),
          )
          .toList(growable: false);
    } catch (error) {
      throw MatchingFailure(detail: error.toString());
    }
  }

  @override
  Future<List<ProviderMatch>> suggestForRequest(
    String requestId, {
    int limit = 10,
  }) async {
    try {
      final rows = await _client.rpc(
        'suggest_nurses_for_request',
        params: {'p_request_id': requestId, 'p_limit': limit},
      );
      return (rows as List)
          .map(
            (row) =>
                ProviderMatch.fromMap(Map<String, dynamic>.from(row as Map)),
          )
          .toList(growable: false);
    } catch (error) {
      throw MatchingFailure(detail: error.toString());
    }
  }
}
