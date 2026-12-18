import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/commission_rule.dart';
import 'commission_repository.dart';

class SupabaseCommissionRepository implements CommissionRepository {
  SupabaseCommissionRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<List<CommissionRule>> fetchActiveRules() async {
    try {
      final rows = await _client
          .from('commission_rules')
          .select()
          .isFilter('effective_to', null)
          .order('effective_from', ascending: false);
      return rows
          .map((row) => CommissionRule.fromMap(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } catch (error) {
      throw CommissionFailure(detail: error.toString());
    }
  }

  @override
  Future<void> addRule({
    required String scope,
    required int rateBps,
    int fixedFeeMinor = 0,
    String currency = 'EGP',
    String? providerId,
    String? providerKind,
    String? institutionId,
    String? label,
  }) async {
    try {
      await _client.from('commission_rules').insert({
        'scope': scope,
        'rate_bps': rateBps,
        'fixed_fee_minor': fixedFeeMinor,
        'currency': currency,
        'provider_id': providerId,
        'provider_kind': providerKind,
        'institution_id': institutionId,
        'label': label,
      });
    } catch (error) {
      throw CommissionFailure(detail: error.toString());
    }
  }

  @override
  Future<void> closeRule(String ruleId) async {
    try {
      await _client
          .from('commission_rules')
          .update({'effective_to': DateTime.now().toUtc().toIso8601String()})
          .eq('id', ruleId);
    } catch (error) {
      throw CommissionFailure(detail: error.toString());
    }
  }
}
