import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/institution_directory.dart';
import '../../data/repositories/directory_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// دليل المؤسسات المعتمدة: بحث، وإرسال طلب خدمة، ومتابعة طلبات المريض.
class InstitutionDirectoryPage extends ConsumerStatefulWidget {
  const InstitutionDirectoryPage({super.key});

  @override
  ConsumerState<InstitutionDirectoryPage> createState() =>
      _InstitutionDirectoryPageState();
}

class _InstitutionDirectoryPageState
    extends ConsumerState<InstitutionDirectoryPage> {
  final _search = TextEditingController();
  Future<
    ({
      List<DirectoryInstitution> institutions,
      List<PatientServiceRequest> requests,
    })
  >?
  _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _load() {
    final repository = ref.read(directoryRepositoryProvider);
    final query = _search.text;
    setState(() {
      _future = () async {
        final institutions = await repository.list(search: query);
        final requests = await repository.fetchMyRequests();
        return (institutions: institutions, requests: requests);
      }();
    });
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _request(DirectoryInstitution institution) async {
    final l10n = AppLocalizations.of(context);
    final notes = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.directoryRequestTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(institution.name),
            const SizedBox(height: 12),
            TextField(
              controller: notes,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.directoryRequestNotes,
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
            child: Text(l10n.directorySendRequest),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref
          .read(directoryRepositoryProvider)
          .createServiceRequest(
            institutionId: institution.id,
            notes: notes.text.trim().isEmpty ? null : notes.text,
          );
      _load();
      _notify(l10n.directoryRequestSent);
    } on DirectoryFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'assigned' => l10n.institutionRequestAssignedStatus,
    'scheduled' => l10n.institutionRequestScheduled,
    'completed' => l10n.institutionRequestCompleted,
    'cancelled' => l10n.institutionRequestCancelled,
    _ => l10n.institutionRequestNew,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.directoryTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final role = ref.read(sessionProvider).value?.primaryRole;
            context.go(role == null ? Routes.signIn : Routes.homeFor(role));
          },
        ),
      ],
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _load(),
                decoration: InputDecoration(
                  hintText: l10n.directorySearchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child:
                  FutureBuilder<
                    ({
                      List<DirectoryInstitution> institutions,
                      List<PatientServiceRequest> requests,
                    })
                  >(
                    future: _future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return LoadingView(message: l10n.commonLoading);
                      }
                      if (snapshot.hasError) {
                        return ErrorView(
                          message: snapshot.error is DirectoryFailure
                              ? l10n.errorNetwork
                              : l10n.errorUnexpected,
                          retryLabel: l10n.commonRetry,
                          onRetry: _load,
                        );
                      }
                      final institutions =
                          snapshot.data?.institutions ??
                          const <DirectoryInstitution>[];
                      final requests =
                          snapshot.data?.requests ??
                          const <PatientServiceRequest>[];

                      if (institutions.isEmpty && requests.isEmpty) {
                        return EmptyView(
                          icon: Icons.apartment_outlined,
                          title: l10n.directoryEmpty,
                        );
                      }

                      return ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          for (final institution in institutions)
                            Card(
                              child: ListTile(
                                leading: const Icon(Icons.apartment_outlined),
                                title: Text(institution.name),
                                subtitle: Text(
                                  [
                                    institution.isAgency
                                        ? l10n.institutionTypeAgency
                                        : l10n.institutionTypeHospital,
                                    if (institution.city != null)
                                      institution.city!,
                                    l10n.directoryCounts(
                                      institution.nursesCount,
                                      institution.servicesCount,
                                    ),
                                  ].join(' — '),
                                  style: theme.textTheme.bodySmall,
                                ),
                                trailing: TextButton(
                                  onPressed: () => _request(institution),
                                  child: Text(l10n.directorySendRequest),
                                ),
                              ),
                            ),
                          if (requests.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              l10n.directoryMyRequests,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            for (final request in requests)
                              Card(
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.assignment_outlined,
                                  ),
                                  title: Text(
                                    request.institutionName ??
                                        l10n.directoryMyRequests,
                                  ),
                                  subtitle: Text(
                                    [
                                      if (request.notes != null) request.notes!,
                                      _statusLabel(l10n, request.status),
                                    ].join(' — '),
                                  ),
                                ),
                              ),
                          ],
                        ],
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
