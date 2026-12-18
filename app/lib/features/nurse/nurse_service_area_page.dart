import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/services/location_service.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/nurse_service_area.dart';
import '../../data/repositories/nurse_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// منطقة عمل الممرض ومشاركة الموقع الحالي بموافقته.
/// المنطقة وصف إداري عام يظهر للمرضى؛ الإحداثيات تبقى خاصة وتُستخدم للمسافة فقط.
class NurseServiceAreaPage extends ConsumerStatefulWidget {
  const NurseServiceAreaPage({super.key});

  @override
  ConsumerState<NurseServiceAreaPage> createState() =>
      _NurseServiceAreaPageState();
}

class _NurseServiceAreaPageState extends ConsumerState<NurseServiceAreaPage> {
  final _governorate = TextEditingController();
  final _city = TextEditingController();
  final _neighborhoods = TextEditingController();
  Future<({String? providerId, bool shared, bool tracking})>? _future;
  bool _saving = false;
  bool _busy = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _governorate.dispose();
    _city.dispose();
    _neighborhoods.dispose();
    super.dispose();
  }

  void _load() {
    final profileId = ref.read(sessionProvider).value?.session?.userId;
    final repository = ref.read(nurseRepositoryProvider);
    setState(() {
      _future = () async {
        if (profileId == null) {
          return (providerId: null, shared: false, tracking: false);
        }
        final providerId = await repository.fetchProviderId(profileId);
        if (providerId == null) {
          return (providerId: null, shared: false, tracking: false);
        }
        final area = await repository.fetchServiceArea(providerId);
        final shared = await repository.isLocationShared(providerId);
        final tracking = await repository.isTrackingShared(providerId);
        if (area != null && !_loaded) {
          _loaded = true;
          _governorate.text = area.governorate;
          _city.text = area.city;
          _neighborhoods.text = area.neighborhoods.join(', ');
        }
        return (providerId: providerId, shared: shared, tracking: tracking);
      }();
    });
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save(String providerId) async {
    final l10n = AppLocalizations.of(context);
    if (_governorate.text.trim().length < 2 || _city.text.trim().length < 2) {
      _notify(l10n.areaRequired);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(nurseRepositoryProvider)
          .saveServiceArea(
            NurseServiceArea(
              providerId: providerId,
              governorate: _governorate.text,
              city: _city.text,
              neighborhoods: _neighborhoods.text
                  .split(RegExp('[,\u060C]'))
                  .map((value) => value.trim())
                  .where((value) => value.isNotEmpty)
                  .toList(growable: false),
            ),
          );
      _notify(l10n.areaSaved);
    } on NurseFailure {
      _notify(l10n.errorUnexpected);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _toggleSharing(String providerId, bool shared) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      if (!shared) {
        await ref.read(nurseRepositoryProvider).clearLocation(providerId);
        _notify(l10n.areaLocationStopped);
        _load();
        return;
      }

      final position = await ref
          .read(locationServiceProvider)
          .currentPosition();
      if (position == null) {
        _notify(l10n.areaLocationUnavailable);
        return;
      }
      await ref
          .read(nurseRepositoryProvider)
          .shareLocation(
            providerId: providerId,
            latitude: position.latitude,
            longitude: position.longitude,
            city: _city.text.trim().isEmpty ? null : _city.text.trim(),
          );
      _notify(l10n.areaLocationShared);
      _load();
    } on LocationFailure catch (failure) {
      _notify(
        failure.kind == 'denied'
            ? l10n.areaLocationDenied
            : l10n.areaLocationDisabled,
      );
    } on NurseFailure {
      _notify(l10n.errorUnexpected);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleTracking(String providerId, bool value) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(nurseRepositoryProvider)
          .setTrackingShared(providerId: providerId, shared: value);
      _notify(value ? l10n.areaTrackingOn : l10n.areaTrackingOff);
      _load();
    } on NurseFailure {
      _notify(l10n.errorUnexpected);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.areaTitle,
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
      body: FutureBuilder<({String? providerId, bool shared, bool tracking})>(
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
          final data = snapshot.data;
          if (data?.providerId == null) {
            return EmptyView(
              icon: Icons.badge_outlined,
              title: l10n.nurseNoProviderTitle,
              message: l10n.nurseNoProviderBody,
            );
          }
          final providerId = data!.providerId!;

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
                        l10n.areaPrivacyNote,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _governorate,
                        decoration: InputDecoration(
                          labelText: l10n.areaGovernorate,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _city,
                        decoration: InputDecoration(labelText: l10n.areaCity),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _neighborhoods,
                        decoration: InputDecoration(
                          labelText: l10n.areaNeighborhoods,
                          helperText: l10n.areaNeighborhoodsHint,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _saving ? null : () => _save(providerId),
                        child: Text(l10n.commonSave),
                      ),
                      const Divider(height: 40),
                      SwitchListTile(
                        value: data.shared,
                        onChanged: _busy
                            ? null
                            : (value) => _toggleSharing(providerId, value),
                        title: Text(l10n.areaShareLocation),
                        subtitle: Text(l10n.areaShareHint),
                        contentPadding: EdgeInsets.zero,
                      ),
                      SwitchListTile(
                        value: data.tracking,
                        onChanged: _busy
                            ? null
                            : (value) => _toggleTracking(providerId, value),
                        title: Text(l10n.areaShareTracking),
                        subtitle: Text(l10n.areaShareTrackingHint),
                        contentPadding: EdgeInsets.zero,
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
