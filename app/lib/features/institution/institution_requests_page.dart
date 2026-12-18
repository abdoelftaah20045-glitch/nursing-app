import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/institution.dart';
import '../../data/repositories/institution_repository.dart';
import '../../data/repositories/matching_repository.dart';
import '../../data/models/provider_match.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/bookings_page.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// علامة داخلية لخيار «إسناد يدوي» في نافذة الاقتراحات.
const String _manualMarker = '__manual__';

/// طلبات الخدمة الواردة للمؤسسة، وإسناد كل طلب إلى ممرض.
class InstitutionRequestsPage extends ConsumerStatefulWidget {
  const InstitutionRequestsPage({super.key});

  @override
  ConsumerState<InstitutionRequestsPage> createState() =>
      _InstitutionRequestsPageState();
}

class _InstitutionRequestsPageState
    extends ConsumerState<InstitutionRequestsPage> {
  Future<
    ({
      Institution? institution,
      List<ServiceRequestItem> requests,
      List<InstitutionNurse> nurses,
    })
  >?
  _future;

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
          return (
            institution: null,
            requests: <ServiceRequestItem>[],
            nurses: <InstitutionNurse>[],
          );
        }
        final institution = await repository.fetchMine(profileId);
        if (institution == null) {
          return (
            institution: null,
            requests: <ServiceRequestItem>[],
            nurses: <InstitutionNurse>[],
          );
        }
        return (
          institution: institution,
          requests: await repository.fetchRequests(institution.id),
          nurses: await repository.fetchNurses(institution.id),
        );
      }();
    });
  }

  Future<void> _assign(
    ServiceRequestItem request,
    List<InstitutionNurse> nurses,
  ) async {
    final l10n = AppLocalizations.of(context);
    if (nurses.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.institutionNursesEmpty)));
      return;
    }

    final providerId = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.institutionAssignNurse),
        children: [
          for (final nurse in nurses)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(nurse.providerId),
              child: Text(nurse.displayName),
            ),
        ],
      ),
    );
    if (providerId == null) return;
    await _doAssign(request, providerId);
  }

  Future<void> _doAssign(ServiceRequestItem request, String providerId) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(institutionRepositoryProvider)
          .assignRequest(requestId: request.id, providerId: providerId);
      _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.institutionRequestAssigned)),
        );
      }
    } on InstitutionFailure {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.errorUnexpected)));
      }
    }
  }

  /// المطابقة التلقائية: قاعدة البيانات ترتّب ممرضي المؤسسة المناسبين للطلب،
  /// والموظف يختار من الترتيب. الاقتراح لا يُسند شيئًا بنفسه.
  Future<void> _suggest(
    ServiceRequestItem request,
    List<InstitutionNurse> nurses,
  ) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    List<ProviderMatch> matches;
    try {
      matches = await ref
          .read(matchingRepositoryProvider)
          .suggestForRequest(request.id);
    } on MatchingFailure {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errorUnexpected)));
      return;
    }
    if (!mounted) return;
    if (matches.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.institutionSuggestEmpty)));
      return;
    }

    final providerId = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.institutionSuggestNurse),
        children: [
          for (final match in matches)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(match.providerId),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(match.displayName),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (match.priceMinor != null)
                        formatMinor(match.priceMinor!, match.currency),
                      if (match.distanceBand != null)
                        l10n.searchDistanceBand(match.distanceBand!),
                      if (match.rating > 0) match.rating.toStringAsFixed(1),
                    ].join(' — '),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          const Divider(),
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(_manualMarker),
            child: Text(l10n.institutionAssignNurse),
          ),
        ],
      ),
    );
    if (providerId == null) return;
    if (providerId == _manualMarker) {
      await _assign(request, nurses);
      return;
    }
    await _doAssign(request, providerId);
  }

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'new' => l10n.institutionRequestNew,
    'assigned' => l10n.institutionRequestAssignedStatus,
    'scheduled' => l10n.institutionRequestScheduled,
    'completed' => l10n.institutionRequestCompleted,
    _ => l10n.institutionRequestCancelled,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.institutionRequests,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.institutionProfile),
        ),
      ],
      body:
          FutureBuilder<
            ({
              Institution? institution,
              List<ServiceRequestItem> requests,
              List<InstitutionNurse> nurses,
            })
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
              if (bundle?.institution == null) {
                return EmptyView(
                  icon: Icons.apartment_outlined,
                  title: l10n.institutionEntryNone,
                );
              }
              final requests = bundle!.requests;

              if (requests.isEmpty) {
                return EmptyView(
                  icon: Icons.assignment_outlined,
                  title: l10n.institutionRequestsEmpty,
                );
              }

              return SafeArea(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.assignment_outlined),
                        title: Text(
                          request.patientName ?? l10n.institutionRequests,
                        ),
                        subtitle: Text(
                          [
                            if (request.serviceName != null)
                              request.serviceName!,
                            if (request.notes != null) request.notes!,
                            _statusLabel(l10n, request.status),
                          ].join(' — '),
                        ),
                        trailing: request.status == 'new'
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: l10n.institutionSuggestNurse,
                                    icon: const Icon(Icons.auto_awesome),
                                    onPressed: () =>
                                        _suggest(request, bundle.nurses),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        _assign(request, bundle.nurses),
                                    child: Text(l10n.institutionAssignNurse),
                                  ),
                                ],
                              )
                            : Text(
                                _statusLabel(l10n, request.status),
                                style: theme.textTheme.bodySmall,
                              ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
    );
  }
}
