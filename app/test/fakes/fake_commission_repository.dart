import 'package:nursing_app/data/models/commission_rule.dart';
import 'package:nursing_app/data/repositories/commission_repository.dart';

class FakeCommissionRepository implements CommissionRepository {
  FakeCommissionRepository({List<CommissionRule>? rules})
    : rules = rules ?? <CommissionRule>[];

  final List<CommissionRule> rules;
  final List<String> closed = <String>[];
  bool fail = false;

  @override
  Future<List<CommissionRule>> fetchActiveRules() async {
    if (fail) throw const CommissionFailure();
    return List<CommissionRule>.unmodifiable(rules);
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
    if (fail) throw const CommissionFailure();
    rules.add(
      CommissionRule(
        id: 'rule-${rules.length + 1}',
        scope: scope,
        rateBps: rateBps,
        fixedFeeMinor: fixedFeeMinor,
        currency: currency,
        providerId: providerId,
        providerKind: providerKind,
        institutionId: institutionId,
        label: label,
      ),
    );
  }

  @override
  Future<void> closeRule(String ruleId) async {
    if (fail) throw const CommissionFailure();
    closed.add(ruleId);
    rules.removeWhere((rule) => rule.id == ruleId);
  }
}
