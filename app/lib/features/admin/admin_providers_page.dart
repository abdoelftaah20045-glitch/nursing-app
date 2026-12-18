import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/admin_console.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/app_scaffold.dart';

/// مراجعة مقدّمي الخدمة: اعتماد أو تعليق بسبب.
/// الاعتماد والتعليق يمران على `admin_set_provider_status` في القاعدة، وهي
/// ترفض غير super_admin وتُسجّل العملية في سجل التدقيق.
class AdminProvidersPage extends ConsumerStatefulWidget {
  const AdminProvidersPage({super.key, this.initialStatus = 'pending_review'});

  final String initialStatus;

  @override
  ConsumerState<AdminProvidersPage> createState() => _AdminProvidersPageState();
}

class _AdminProvidersPageState extends ConsumerState<AdminProvidersPage> {
  late String _status;
  late Future<List<AdminProviderRow>> _future;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _future = _load();
  }

  Future<List<AdminProviderRow>> _load() =>
      ref.read(adminConsoleRepositoryProvider).fetchProviders(status: _status);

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

  Future<void> _decide(AdminProviderRow provider, String status) async {
    final l10n = AppLocalizations.of(context);
    String? reason;
    if (status == 'suspended') {
      reason = await _askReason(l10n.adminSuspendReason);
      if (reason == null) return;
    }
    try {
      await ref
          .read(adminConsoleRepositoryProvider)
          .setProviderStatus(
            providerId: provider.id,
            status: status,
            reason: reason,
          );
      _notify(
        status == 'approved'
            ? l10n.adminProviderApproved
            : l10n.adminProviderSuspended,
      );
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
    const statuses = ['pending_review', 'approved', 'suspended'];
    return AppScaffold(
      title: l10n.adminProvidersTitle,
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
            child: FutureBuilder<List<AdminProviderRow>>(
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
                final providers = snapshot.data ?? const <AdminProviderRow>[];
                if (providers.isEmpty) {
                  return EmptyView(
                    icon: Icons.badge_outlined,
                    title: l10n.adminProvidersEmpty,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: providers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final provider = providers[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              provider.displayName,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _statusLabel(l10n, provider.status),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (provider.status != 'approved')
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _decide(provider, 'approved'),
                                    icon: const Icon(Icons.check_rounded),
                                    label: Text(l10n.adminApprove),
                                  ),
                                if (provider.status != 'suspended')
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _decide(provider, 'suspended'),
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
    'approved' => l10n.adminProviderStatusApproved,
    'suspended' => l10n.adminProviderStatusSuspended,
    'pending_review' => l10n.adminProviderStatusPending,
    _ => l10n.adminProviderStatusDraft,
  };
}
