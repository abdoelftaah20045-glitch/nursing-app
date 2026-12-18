import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/admin_console.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/app_scaffold.dart';

/// نظرة عامة للأدمن: أرقام المنصة + قائمة انتظار التوثيق.
/// كل قرار هنا يمر على دالة في القاعدة تتحقق من دور super_admin وتُسجّل
/// العملية في سجل التدقيق؛ الشاشة ليست خط الدفاع.
class AdminOverviewPage extends ConsumerStatefulWidget {
  const AdminOverviewPage({super.key});

  @override
  ConsumerState<AdminOverviewPage> createState() => _AdminOverviewPageState();
}

class _AdminOverviewPageState extends ConsumerState<AdminOverviewPage> {
  late Future<(AdminOverview, List<AdminPendingDocument>)> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<(AdminOverview, List<AdminPendingDocument>)> _load() async {
    final repo = ref.read(adminConsoleRepositoryProvider);
    final overview = await repo.fetchOverview();
    final documents = await repo.fetchPendingDocuments();
    return (overview, documents);
  }

  void _refresh() {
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

  Future<void> _review(AdminPendingDocument document, String decision) async {
    final l10n = AppLocalizations.of(context);
    String? note;
    if (decision == 'rejected') {
      note = await _askReason(l10n.adminRejectReason);
      if (note == null) return;
    }
    try {
      await ref
          .read(adminConsoleRepositoryProvider)
          .reviewDocument(
            documentId: document.id,
            decision: decision,
            note: note,
          );
      _notify(
        decision == 'verified' ? l10n.adminApproveDone : l10n.adminRejectDone,
      );
      _refresh();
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
    return AppScaffold(
      title: l10n.adminOverviewTitle,
      body: FutureBuilder<(AdminOverview, List<AdminPendingDocument>)>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: l10n.errorUnexpected,
              retryLabel: l10n.commonRetry,
              onRetry: _refresh,
            );
          }
          final (overview, documents) = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _StatsGrid(overview: overview),
                const SizedBox(height: 24),
                Text(
                  l10n.adminPendingDocuments,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (documents.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: EmptyView(
                      icon: Icons.verified_outlined,
                      title: l10n.adminPendingDocumentsEmpty,
                    ),
                  )
                else
                  ...documents.map(
                    (document) => _DocumentCard(
                      document: document,
                      onApprove: () => _review(document, 'verified'),
                      onReject: () => _review(document, 'rejected'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.overview});

  final AdminOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = <(String, String)>[
      (l10n.adminStatProviders, '${overview.providersTotal}'),
      (l10n.adminStatPendingVerification, '${overview.documentsPending}'),
      (l10n.adminStatBookings, '${overview.bookingsTotal}'),
      (l10n.adminStatGmv, _money(l10n, overview.gmvMinor)),
      (l10n.adminStatRevenue, _money(l10n, overview.platformRevenueMinor)),
      (l10n.adminStatTickets, '${overview.ticketsOpen}'),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final (label, value) in items)
          SizedBox(
            width: 150,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Text(value, style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _money(AppLocalizations l10n, int minor) {
    final pounds = minor ~/ 100;
    return '$pounds ${l10n.adminCurrencySuffix}';
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.document,
    required this.onApprove,
    required this.onReject,
  });

  final AdminPendingDocument document;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              document.ownerName,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              _typeLabel(l10n, document.documentType),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: onApprove,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.adminApprove),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: onReject,
                  icon: const Icon(Icons.close_rounded),
                  label: Text(l10n.adminReject),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(AppLocalizations l10n, String type) => switch (type) {
    'national_id' => l10n.documentTypeNationalId,
    'nursing_license' => l10n.documentTypeNursingLicense,
    'medical_report' => l10n.documentTypeMedicalReport,
    'prescription' => l10n.documentTypePrescription,
    _ => l10n.documentTypeOther,
  };
}
