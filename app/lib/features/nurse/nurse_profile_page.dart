import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/services/media_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/nurse_profile.dart';
import '../../data/repositories/documents_repository.dart';
import '../../data/repositories/nurse_repository.dart';
import '../../data/repositories/storage_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// بيانات الملف المهني بعد تحميلها من قاعدة البيانات.
typedef NurseBundle = ({
  String? providerId,
  NurseProfile? profile,
  List<NurseCredential> credentials,
});

/// الملف المهني للممرض: الخبرة، نوع الزيارة، نطاق التغطية، المؤهلات، وحالة التحقق.
class NurseProfilePage extends ConsumerStatefulWidget {
  const NurseProfilePage({super.key});

  @override
  ConsumerState<NurseProfilePage> createState() => _NurseProfilePageState();
}

class _NurseProfilePageState extends ConsumerState<NurseProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _about = TextEditingController();
  final _years = TextEditingController();
  final _radius = TextEditingController();

  Future<NurseBundle>? _future;
  bool _loaded = false;
  bool _saving = false;
  bool _homeVisits = true;
  bool _centerVisits = false;
  String? _avatarPath;
  Future<String>? _avatarUrl;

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
          return (
            providerId: null,
            profile: null,
            credentials: <NurseCredential>[],
          );
        }
        final providerId = await repository.fetchProviderId(userId);
        if (providerId == null) {
          return (
            providerId: null,
            profile: null,
            credentials: <NurseCredential>[],
          );
        }
        final profile = await repository.fetchProfile(providerId);
        final credentials = await repository.fetchCredentials(providerId);
        return (
          providerId: providerId,
          profile: profile,
          credentials: credentials,
        );
      }();
    });
  }

  void _fill(NurseProfile? profile) {
    if (_loaded) return;
    _loaded = true;
    if (profile == null) return;
    _about.text = profile.about ?? '';
    _years.text = profile.yearsExperience.toString();
    _radius.text = profile.serviceRadiusKm?.toString() ?? '';
    _homeVisits = profile.homeVisits;
    _centerVisits = profile.centerVisits;
    _avatarPath = profile.avatarPath;
    _avatarUrl = _avatarPath == null ? null : _signedAvatar(_avatarPath!);
  }

  /// صورة البروفايل في مخزن خاص: تُقرأ برابط موقّع قصير العمر، لا برابط عام.
  Future<String> _signedAvatar(String path) => ref
      .read(storageRepositoryProvider)
      .signedUrl(bucket: 'avatars', path: path);

  @override
  void dispose() {
    _about.dispose();
    _years.dispose();
    _radius.dispose();
    super.dispose();
  }

  Future<void> _save(String providerId) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(nurseRepositoryProvider)
          .saveProfile(
            NurseProfile(
              providerId: providerId,
              yearsExperience: int.tryParse(_years.text.trim()) ?? 0,
              about: _about.text,
              homeVisits: _homeVisits,
              centerVisits: _centerVisits,
              serviceRadiusKm: int.tryParse(_radius.text.trim()),
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      }
    } on NurseFailure {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.errorUnexpected)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAvatar(String providerId) async {
    final l10n = AppLocalizations.of(context);
    final fromCamera = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.nurseAvatarGallery),
              onTap: () => Navigator.of(context).pop(false),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.nurseAvatarCamera),
              onTap: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
    if (fromCamera == null) return;

    final userId = ref.read(sessionProvider).value?.session?.userId;
    if (userId == null) return;

    try {
      final media = await ref
          .read(mediaPickerProvider)
          .pickImage(fromCamera: fromCamera);
      if (media == null) return;
      final path =
          '$userId/avatar-${DateTime.now().millisecondsSinceEpoch}.'
          '${media.extension}';
      await ref
          .read(storageRepositoryProvider)
          .upload(
            bucket: 'avatars',
            path: path,
            bytes: media.bytes,
            contentType: media.mimeType,
          );
      await ref
          .read(nurseRepositoryProvider)
          .setAvatarPath(providerId: providerId, path: path);
      if (!mounted) return;
      setState(() {
        _avatarPath = path;
        _avatarUrl = _signedAvatar(path);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.nurseAvatarUpdated)));
    } on StorageFailure {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.nurseAvatarUploadFailed)));
      }
    } on NurseFailure {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.nurseAvatarUploadFailed)));
      }
    }
  }

  Widget _avatar(BuildContext context) {
    final theme = Theme.of(context);
    final url = _avatarUrl;
    if (url == null) {
      return CircleAvatar(
        radius: 40,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.person_outline, size: 36),
      );
    }
    Widget fallback() => CircleAvatar(
      radius: 40,
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.person_outline, size: 36),
    );
    return FutureBuilder<String>(
      future: url,
      builder: (context, snapshot) {
        final link = snapshot.data;
        if (link == null) return fallback();
        return ClipOval(
          child: Image.network(
            link,
            width: 80,
            height: 80,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => fallback(),
          ),
        );
      },
    );
  }

  Future<void> _addCredential(String providerId) async {
    final l10n = AppLocalizations.of(context);
    final title = TextEditingController();
    final issuer = TextEditingController();
    final reference = TextEditingController();
    PickedMedia? document;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.credentialsAdd),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: InputDecoration(labelText: l10n.credentialTitle),
              ),
              TextField(
                controller: issuer,
                decoration: InputDecoration(labelText: l10n.credentialIssuer),
              ),
              TextField(
                controller: reference,
                decoration: InputDecoration(
                  labelText: l10n.credentialReference,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final media = await ref.read(mediaPickerProvider).pickImage();
                  if (media != null) {
                    setDialogState(() => document = media);
                  }
                },
                icon: const Icon(Icons.attach_file),
                label: Text(
                  document == null
                      ? l10n.credentialDocument
                      : l10n.credentialDocumentReady,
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
      ),
    );

    if (confirmed != true || title.text.trim().isEmpty) return;

    String? documentId;
    if (document != null) {
      final userId = ref.read(sessionProvider).value?.session?.userId;
      if (userId == null) return;
      try {
        documentId = await ref
            .read(documentsRepositoryProvider)
            .uploadDocument(
              ownerProfileId: userId,
              documentType: 'nursing_license',
              bytes: document!.bytes,
              mimeType: document!.mimeType,
              fileExtension: document!.extension,
            );
      } on DocumentsFailure {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.credentialDocumentFailed)),
          );
        }
        return;
      }
    }

    try {
      await ref
          .read(nurseRepositoryProvider)
          .addCredential(
            NurseCredential(
              id: '',
              kind: 'license',
              title: title.text,
              issuer: issuer.text,
              referenceNumber: reference.text,
              documentId: documentId,
            ),
            providerId: providerId,
          );
      _loaded = false;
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
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.nurseProfileTitle,
      body: FutureBuilder<NurseBundle>(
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
          _fill(bundle!.profile);
          final verified = bundle.profile?.isVerified ?? false;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _NurseHeader(
                        avatar: _avatar(context),
                        name:
                            ref.watch(sessionProvider).value?.displayName ?? '',
                        verified: verified,
                        yearsExperience: bundle.profile?.yearsExperience ?? 0,
                        credentialsCount: bundle.credentials.length,
                        onChangeAvatar: () => _pickAvatar(bundle.providerId!),
                        changeAvatarTooltip: l10n.nurseAvatarChange,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: verified
                              ? AppStatusColors.of(context).successSurface
                              : AppStatusColors.of(context).warningSurface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              verified
                                  ? Icons.verified_user_outlined
                                  : Icons.hourglass_bottom,
                              color: verified
                                  ? AppStatusColors.of(context).success
                                  : AppStatusColors.of(context).warning,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    verified
                                        ? l10n.verificationVerified
                                        : l10n.verificationPending,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: verified
                                          ? AppStatusColors.of(context).success
                                          : AppStatusColors.of(context).warning,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.verificationHint,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _years,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.fieldYearsExperience,
                              ),
                              validator: (value) {
                                final number = int.tryParse(
                                  (value ?? '').trim(),
                                );
                                if (number == null ||
                                    number < 0 ||
                                    number > 60) {
                                  return l10n.validationRequired;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _about,
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: l10n.fieldAbout,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _radius,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.fieldServiceRadius,
                              ),
                            ),
                            SwitchListTile(
                              value: _homeVisits,
                              onChanged: (value) =>
                                  setState(() => _homeVisits = value),
                              title: Text(l10n.fieldHomeVisits),
                              contentPadding: EdgeInsets.zero,
                            ),
                            SwitchListTile(
                              value: _centerVisits,
                              onChanged: (value) =>
                                  setState(() => _centerVisits = value),
                              title: Text(l10n.fieldCenterVisits),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _saving
                            ? null
                            : () => _save(bundle.providerId!),
                        child: Text(l10n.commonSave),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.map_outlined),
                          title: Text(l10n.areaTitle),
                          subtitle: Text(l10n.areaPrivacyNote),
                          trailing: const Icon(Icons.chevron_left),
                          onTap: () => context.push(Routes.nurseServiceArea),
                        ),
                      ),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.schedule_outlined),
                          title: Text(l10n.availabilityTitle),
                          subtitle: Text(l10n.availabilityHint),
                          trailing: const Icon(Icons.chevron_left),
                          onTap: () => context.push(Routes.nurseAvailability),
                        ),
                      ),
                      const Divider(height: 40),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.credentialsTitle,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _addCredential(bundle.providerId!),
                            icon: const Icon(Icons.add),
                            label: Text(l10n.credentialsAdd),
                          ),
                        ],
                      ),
                      if (bundle.credentials.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(l10n.credentialsEmpty),
                        ),
                      for (final credential in bundle.credentials)
                        Card(
                          child: ListTile(
                            leading: Icon(
                              credential.isVerified
                                  ? Icons.verified
                                  : Icons.pending_outlined,
                            ),
                            title: Text(credential.title),
                            subtitle: Text(
                              [
                                if (credential.issuer != null)
                                  credential.issuer!,
                                if (credential.referenceNumber != null)
                                  credential.referenceNumber!,
                              ].join(' — '),
                            ),
                            trailing: Text(
                              credential.isVerified
                                  ? l10n.verificationVerified
                                  : l10n.verificationPending,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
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

/// رأس الملف المهني: غلاف أزرق + صورة + شارة التحقق + صف أرقام حقيقية.
class _NurseHeader extends StatelessWidget {
  const _NurseHeader({
    required this.avatar,
    required this.name,
    required this.verified,
    required this.yearsExperience,
    required this.credentialsCount,
    required this.onChangeAvatar,
    required this.changeAvatarTooltip,
  });

  final Widget avatar;
  final String name;
  final bool verified;
  final int yearsExperience;
  final int credentialsCount;
  final VoidCallback onChangeAvatar;
  final String changeAvatarTooltip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = AppStatusColors.of(context);

    return Column(
      children: [
        Container(
          height: 104,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [theme.colorScheme.primary, AppColors.brandDark],
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -38),
          child: Column(
            children: [
              Stack(
                alignment: AlignmentDirectional.bottomEnd,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      shape: BoxShape.circle,
                    ),
                    child: avatar,
                  ),
                  IconButton.filledTonal(
                    tooltip: changeAvatarTooltip,
                    onPressed: onChangeAvatar,
                    icon: const Icon(Icons.photo_camera_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(name, style: theme.textTheme.titleLarge),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: verified
                      ? status.successSurface
                      : status.warningSurface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  verified ? l10n.nurseVerifiedBadge : l10n.nursePendingBadge,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: verified ? status.success : status.warning,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    _Stat(
                      value: '$yearsExperience',
                      label: l10n.nurseStatYears,
                    ),
                    _Stat(
                      value: '$credentialsCount',
                      label: l10n.nurseStatCredentials,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// رقم وتسميته داخل صف الأرقام.
class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
