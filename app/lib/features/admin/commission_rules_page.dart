import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/commission_rule.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/commission_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/bookings_page.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// قواعد العمولة المتغيرة: عرض القواعد السارية، إضافة قاعدة، وإغلاق قاعدة.
/// لا توجد نسبة افتراضية في التطبيق: النسبة تُدخل هنا وتُحفظ في قاعدة البيانات.
class CommissionRulesPage extends ConsumerStatefulWidget {
  const CommissionRulesPage({super.key});

  @override
  ConsumerState<CommissionRulesPage> createState() =>
      _CommissionRulesPageState();
}

class _CommissionRulesPageState extends ConsumerState<CommissionRulesPage> {
  Future<List<CommissionRule>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _future = ref.read(commissionRepositoryProvider).fetchActiveRules();
    });
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _scopeLabel(AppLocalizations l10n, CommissionRule rule) =>
      switch (rule.effectiveScope) {
        'provider' => l10n.commissionScopeProvider,
        'institution' => l10n.commissionScopeInstitution,
        'provider_kind' => l10n.commissionScopeKind,
        _ => l10n.commissionScopePlatform,
      };

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    var scope = 'platform';
    final rate = TextEditingController();
    final fixedFee = TextEditingController();
    final label = TextEditingController();
    var providerKind = 'nurse';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.commissionAddRule),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InputDecorator(
                  decoration: InputDecoration(labelText: l10n.commissionScope),
                  child: DropdownButton<String>(
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    value: scope,
                    items: [
                      DropdownMenuItem(
                        value: 'platform',
                        child: Text(l10n.commissionScopePlatform),
                      ),
                      DropdownMenuItem(
                        value: 'provider_kind',
                        child: Text(l10n.commissionScopeKind),
                      ),
                    ],
                    onChanged: (value) =>
                        setDialogState(() => scope = value ?? 'platform'),
                  ),
                ),
                if (scope == 'provider_kind')
                  InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.commissionProviderKind,
                    ),
                    child: DropdownButton<String>(
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      value: providerKind,
                      items: [
                        DropdownMenuItem(
                          value: 'nurse',
                          child: Text(l10n.commissionKindNurse),
                        ),
                        DropdownMenuItem(
                          value: 'institution',
                          child: Text(l10n.commissionKindInstitution),
                        ),
                      ],
                      onChanged: (value) =>
                          setDialogState(() => providerKind = value ?? 'nurse'),
                    ),
                  ),
                TextField(
                  controller: rate,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.commissionRatePercent,
                    helperText: l10n.commissionRateHint,
                  ),
                ),
                TextField(
                  controller: fixedFee,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.commissionFixedFee,
                  ),
                ),
                TextField(
                  controller: label,
                  decoration: InputDecoration(labelText: l10n.commissionLabel),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;
    final percent = double.tryParse(rate.text.trim().replaceAll(',', '.'));
    if (percent == null || percent < 0 || percent > 100) {
      _notify(l10n.commissionRateInvalid);
      return;
    }

    try {
      await ref
          .read(commissionRepositoryProvider)
          .addRule(
            scope: scope,
            rateBps: (percent * 100).round(),
            fixedFeeMinor: int.tryParse(fixedFee.text.trim()) ?? 0,
            providerKind: scope == 'provider_kind' ? providerKind : null,
            label: label.text.trim().isEmpty ? null : label.text.trim(),
          );
      _load();
      _notify(l10n.commissionRuleSaved);
    } on CommissionFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  Future<void> _close(CommissionRule rule) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(commissionRepositoryProvider).closeRule(rule.id);
      _load();
      _notify(l10n.commissionRuleClosed);
    } on CommissionFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final role = ref.watch(
      sessionProvider.select((value) => value.value?.primaryRole),
    );

    return AppScaffold(
      title: l10n.commissionRulesTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final current = ref.read(sessionProvider).value?.primaryRole;
            context.go(
              current == null ? Routes.signIn : Routes.homeFor(current),
            );
          },
        ),
      ],
      body: role != UserRole.superAdmin
          ? EmptyView(icon: Icons.lock_outline, title: l10n.commissionAdminOnly)
          : FutureBuilder<List<CommissionRule>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return LoadingView(message: l10n.commonLoading);
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: snapshot.error is CommissionFailure
                        ? l10n.errorNetwork
                        : l10n.errorUnexpected,
                    retryLabel: l10n.commonRetry,
                    onRetry: _load,
                  );
                }
                final rules = snapshot.data ?? const <CommissionRule>[];
                if (rules.isEmpty) {
                  return EmptyView(
                    icon: Icons.percent_outlined,
                    title: l10n.commissionRulesEmpty,
                    message: l10n.commissionRulesEmptyHint,
                  );
                }

                return SafeArea(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: rules.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final rule = rules[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.percent_outlined),
                          title: Text(rule.label ?? _scopeLabel(l10n, rule)),
                          subtitle: Text(
                            [
                              _scopeLabel(l10n, rule),
                              l10n.commissionRateValue(
                                rule.ratePercent.toStringAsFixed(2),
                              ),
                              if (rule.fixedFeeMinor > 0)
                                formatMinor(rule.fixedFeeMinor, rule.currency),
                            ].join(' — '),
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: TextButton(
                            onPressed: () => _close(rule),
                            child: Text(l10n.commissionCloseRule),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: role == UserRole.superAdmin
          ? FloatingActionButton.extended(
              onPressed: _add,
              icon: const Icon(Icons.add),
              label: Text(l10n.commissionAddRule),
            )
          : null,
    );
  }
}
