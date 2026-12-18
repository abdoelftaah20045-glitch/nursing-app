import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/nurse_profile.dart';
import '../../data/repositories/nurse_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/bookings_page.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// خدمات الممرض وأسعارها: كل سعر جديد يُغلق السعر السابق ولا يغيّر أي حجز قديم.
class NurseServicesPage extends ConsumerStatefulWidget {
  const NurseServicesPage({super.key});

  @override
  ConsumerState<NurseServicesPage> createState() => _NurseServicesPageState();
}

class _NurseServicesPageState extends ConsumerState<NurseServicesPage> {
  Future<List<NurseServiceItem>>? _future;
  String? _providerId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final userId = ref.read(sessionProvider).value?.session?.userId;
    final repository = ref.read(nurseRepositoryProvider);
    setState(() {
      _future = () async {
        if (userId == null) return <NurseServiceItem>[];
        final providerId = await repository.fetchProviderId(userId);
        _providerId = providerId;
        if (providerId == null) return <NurseServiceItem>[];
        return repository.fetchServices(providerId);
      }();
    });
  }

  Future<void> _editPrice(NurseServiceItem item) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: item.priceMinor == null ? '' : (item.priceMinor! ~/ 100).toString(),
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.priceTitle),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.priceAmount,
            suffixText: item.currency,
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
    );

    final amount = int.tryParse(controller.text.trim());
    if (confirmed != true || amount == null || amount <= 0) return;

    try {
      await ref
          .read(nurseRepositoryProvider)
          .setPrice(
            providerServiceId: item.providerServiceId,
            amountMinor: amount * 100,
            currency: item.currency,
          );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      }
      _load();
    } on NurseFailure {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.errorUnexpected)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      title: l10n.nurseServicesTitle,
      body: FutureBuilder<List<NurseServiceItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(message: l10n.commonLoading);
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: l10n.errorNetwork,
              retryLabel: l10n.commonRetry,
              onRetry: _load,
            );
          }
          final services = snapshot.data ?? const <NurseServiceItem>[];
          if (_providerId == null) {
            return EmptyView(
              icon: Icons.badge_outlined,
              title: l10n.nurseNoProviderTitle,
              message: l10n.nurseNoProviderBody,
            );
          }
          if (services.isEmpty) {
            return EmptyView(
              icon: Icons.medical_services_outlined,
              title: l10n.nurseServicesEmpty,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: services.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = services[index];
              final theme = Theme.of(context);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.isApproved
                            ? Icons.check_circle_outline
                            : Icons.pending_outlined,
                        color: item.isApproved
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outline,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.serviceName,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.hasPrice
                                  ? formatMinor(item.priceMinor!, item.currency)
                                  : l10n.priceNotSet,
                              style: theme.textTheme.bodyMedium,
                            ),
                            Text(
                              approvalText(l10n, item.approvalStatus),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: item.isApproved
                            ? () => _editPrice(item)
                            : null,
                        child: Text(l10n.priceEdit),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

String approvalText(AppLocalizations l10n, String status) => switch (status) {
  'approved' => l10n.serviceApproved,
  'pending' => l10n.servicePending,
  'rejected' => l10n.serviceRejected,
  'suspended' => l10n.serviceSuspended,
  _ => status,
};
