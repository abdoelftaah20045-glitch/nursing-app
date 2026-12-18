import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/admin_console.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/app_scaffold.dart';

/// اعتماد المؤسسات: اعتماد، تعليق، أو إغلاق — وكلها بسبب مطلوب عند التعليق.
/// القاعدة هي التي تفرض ذلك في `admin_set_institution_status`.
class AdminInstitutionsPage extends ConsumerStatefulWidget {
  const AdminInstitutionsPage({super.key, this.initialStatus = 'pending'});

  final String initialStatus;

  @override
  ConsumerState<AdminInstitutionsPage> createState() =>
      _AdminInstitutionsPageState();
}

class _AdminInstitutionsPageState extends ConsumerState<AdminInstitutionsPage> {
  late String _status;
  late Future<List<AdminInstitutionRow>> _future;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _future = _load();
  }

  Future<List<AdminInstitutionRow>> _load() => ref
      .read(adminConsoleRepositoryProvider)
      .fetchInstitutions(status: _status);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _decide(AdminInstitutionRow institution, String status) async {
    final l10n = AppLocalizations.of(context);
    String? reason;
    if (status == 'suspended' || status == 'closed') {
      reason = await _askReason(l10n.adminInstitutionReason);
      if (reason == null) return;
    }
    try {
      await ref
          .read(adminConsoleRepositoryProvider)
          .setInstitutionStatus(
            institutionId: institution.id,
            status: status,
            reason: reason,
          );
      _notify(l10n.adminInstitutionUpdated);
      _reload();
    } catch (error) {
      _notify(l10n.adminActionFailed);
    }
  }

  Future<String?> _askReason(String title) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              Navigator.of(context).pop(value.isEmpty ? null : value);
            },
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const statuses = ['pending', 'active', 'suspended', 'closed'];
    return AppScaffold(
      title: l10n.adminInstitutionsTitle,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Wrap(
              spacing: 8,
              children: [
                for (final status in statuses)
                  ChoiceChip(
                    label: Text(_statusLabel(l10n, status)),
                    selected: _status == status,
                    onSelected: (_) {
                      setState(() {
                        _status = status;
                        _future = _load();
                      });
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<AdminInstitutionRow>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingView();
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: l10n.errorUnexpected,
                    retryLabel: l10n.commonRetry,
                    onRetry: _reload,
                  );
                }
                final institutions =
                    snapshot.data ?? const <AdminInstitutionRow>[];
                if (institutions.isEmpty) {
                  return EmptyView(
                    icon: Icons.apartment_outlined,
                    title: l10n.adminInstitutionsEmpty,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: institutions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final institution = institutions[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              institution.name,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _statusLabel(l10n, institution.status),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (institution.status != 'active')
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _decide(institution, 'active'),
                                    icon: const Icon(Icons.check_rounded),
                                    label: Text(l10n.adminApprove),
                                  ),
                                if (institution.status != 'suspended')
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _decide(institution, 'suspended'),
                                    icon: const Icon(Icons.block_rounded),
                                    label: Text(l10n.adminSuspend),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'active' => l10n.adminInstitutionStatusActive,
    'suspended' => l10n.adminInstitutionStatusSuspended,
    'closed' => l10n.adminInstitutionStatusClosed,
    _ => l10n.adminInstitutionStatusPending,
  };
}
