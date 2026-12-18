import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/availability_rule.dart';
import '../../data/repositories/nurse_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// أوقات عمل الممرض الأسبوعية كما هي محفوظة في availability_rules.
typedef AvailabilityBundle = ({
  String? providerId,
  List<AvailabilityRule> rules,
});

class NurseAvailabilityPage extends ConsumerStatefulWidget {
  const NurseAvailabilityPage({super.key});

  @override
  ConsumerState<NurseAvailabilityPage> createState() =>
      _NurseAvailabilityPageState();
}

class _NurseAvailabilityPageState
    extends ConsumerState<NurseAvailabilityPage> {
  Future<AvailabilityBundle>? _future;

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
        if (userId == null) {
          return (providerId: null, rules: <AvailabilityRule>[]);
        }
        final providerId = await repository.fetchProviderId(userId);
        if (providerId == null) {
          return (providerId: null, rules: <AvailabilityRule>[]);
        }
        return (
          providerId: providerId,
          rules: await repository.fetchAvailability(providerId),
        );
      }();
    });
  }

  String _weekdayLabel(AppLocalizations l10n, int weekday) => switch (weekday) {
    0 => l10n.weekdaySunday,
    1 => l10n.weekdayMonday,
    2 => l10n.weekdayTuesday,
    3 => l10n.weekdayWednesday,
    4 => l10n.weekdayThursday,
    5 => l10n.weekdayFriday,
    6 => l10n.weekdaySaturday,
    _ => '',
  };

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _add(String providerId) async {
    final l10n = AppLocalizations.of(context);
    var weekday = AvailabilityRule.fromDartWeekday(DateTime.now().weekday);
    var start = 9 * 60;
    var end = 17 * 60;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.availabilityAdd),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.availabilityWeekday,
                ),
                child: DropdownButton<int>(
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  value: weekday,
                  items: [
                    for (var day = 0; day < 7; day++)
                      DropdownMenuItem<int>(
                        value: day,
                        child: Text(_weekdayLabel(l10n, day)),
                      ),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => weekday = value ?? weekday),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: start ~/ 60,
                            minute: start % 60,
                          ),
                        );
                        if (picked != null) {
                          setDialogState(
                            () => start = picked.hour * 60 + picked.minute,
                          );
                        }
                      },
                      child: Text(
                        '${l10n.fieldFrom} ${AvailabilityRule.formatMinutes(start)}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: end ~/ 60,
                            minute: end % 60,
                          ),
                        );
                        if (picked != null) {
                          setDialogState(
                            () => end = picked.hour * 60 + picked.minute,
                          );
                        }
                      },
                      child: Text(
                        '${l10n.fieldTo} ${AvailabilityRule.formatMinutes(end)}',
                      ),
                    ),
                  ),
                ],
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
      ),
    );

    if (confirmed != true) return;
    if (end <= start) {
      _notify(l10n.availabilityInvalidWindow);
      return;
    }
    try {
      await ref
          .read(nurseRepositoryProvider)
          .addAvailability(
            providerId: providerId,
            weekday: weekday,
            startMinutes: start,
            endMinutes: end,
          );
      _load();
      _notify(l10n.availabilitySaved);
    } on NurseFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  Future<void> _delete(AvailabilityRule rule) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(nurseRepositoryProvider).deleteAvailability(rule.id);
      _load();
      _notify(l10n.availabilityDeleted);
    } on NurseFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.availabilityTitle,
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
      body: FutureBuilder<AvailabilityBundle>(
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
          if (bundle?.providerId == null) {
            return EmptyView(
              icon: Icons.badge_outlined,
              title: l10n.nurseNoProviderTitle,
              message: l10n.nurseNoProviderBody,
            );
          }
          final rules = bundle!.rules;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.availabilityHint,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (rules.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(l10n.availabilityEmpty),
                        ),
                      for (final rule in rules)
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.schedule_outlined),
                            title: Text(_weekdayLabel(l10n, rule.weekday)),
                            subtitle: Text(
                              '${rule.startLabel} - ${rule.endLabel}',
                            ),
                            trailing: IconButton(
                              tooltip: l10n.availabilityDelete,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _delete(rule),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => _add(bundle.providerId!),
                        icon: const Icon(Icons.add),
                        label: Text(l10n.availabilityAdd),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
