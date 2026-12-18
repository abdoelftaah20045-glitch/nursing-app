import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/institution.dart';
import '../../data/repositories/institution_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// فروع المؤسسة: عرض وإضافة وحذف.
class InstitutionBranchesPage extends ConsumerStatefulWidget {
  const InstitutionBranchesPage({super.key});

  @override
  ConsumerState<InstitutionBranchesPage> createState() =>
      _InstitutionBranchesPageState();
}

class _InstitutionBranchesPageState
    extends ConsumerState<InstitutionBranchesPage> {
  Future<({String? institutionId, List<InstitutionBranch> branches})>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final profileId = ref.read(sessionProvider).value?.session?.userId;
    final repository = ref.read(institutionRepositoryProvider);
    setState(() {
      _future = () async {
        if (profileId == null) {
          return (institutionId: null, branches: <InstitutionBranch>[]);
        }
        final institution = await repository.fetchMine(profileId);
        if (institution == null) {
          return (institutionId: null, branches: <InstitutionBranch>[]);
        }
        return (
          institutionId: institution.id,
          branches: await repository.fetchBranches(institution.id),
        );
      }();
    });
  }

  Future<void> _add(String institutionId) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final city = TextEditingController();
    final phone = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.institutionAddBranch),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: l10n.institutionBranchName,
              ),
            ),
            TextField(
              controller: city,
              decoration: InputDecoration(labelText: l10n.institutionCity),
            ),
            TextField(
              controller: phone,
              decoration: InputDecoration(
                labelText: l10n.institutionContactPhone,
              ),
            ),
          ],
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

    if (confirmed != true || name.text.trim().length < 2) return;
    try {
      await ref
          .read(institutionRepositoryProvider)
          .addBranch(
            institutionId: institutionId,
            name: name.text,
            city: city.text.isEmpty ? null : city.text,
            phone: phone.text.isEmpty ? null : phone.text,
          );
      _load();
    } on InstitutionFailure {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.errorUnexpected)));
      }
    }
  }

  Future<void> _delete(InstitutionBranch branch) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(institutionRepositoryProvider).deleteBranch(branch.id);
      _load();
    } on InstitutionFailure {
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
      title: l10n.institutionBranches,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.institutionProfile),
        ),
      ],
      body:
          FutureBuilder<
            ({String? institutionId, List<InstitutionBranch> branches})
          >(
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
              final bundle = snapshot.data;
              if (bundle?.institutionId == null) {
                return EmptyView(
                  icon: Icons.apartment_outlined,
                  title: l10n.institutionEntryNone,
                );
              }
              final branches = bundle!.branches;

              return SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: branches.isEmpty
                          ? EmptyView(
                              icon: Icons.store_mall_directory_outlined,
                              title: l10n.institutionBranchesEmpty,
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: branches.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final branch = branches[index];
                                return Card(
                                  child: ListTile(
                                    leading: const Icon(Icons.store_outlined),
                                    title: Text(branch.name),
                                    subtitle: Text(
                                      [
                                        if (branch.city != null) branch.city!,
                                        if (branch.phone != null) branch.phone!,
                                      ].join(' — '),
                                    ),
                                    trailing: IconButton(
                                      tooltip: l10n.commonDelete,
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _delete(branch),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _add(bundle.institutionId!),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.institutionAddBranch),
                        ),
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
