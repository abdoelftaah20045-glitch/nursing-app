import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n_messages.dart';
import '../../core/localization/language_names.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/state_views.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/account.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_messages.dart';
import '../auth/validators.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';
import '../shell/home_bottom_bar.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _fill(AccountState account) {
    if (_initialized) return;
    _name.text = account.profile?.fullName ?? '';
    _phone.text = account.profile?.phone ?? '';
    _initialized = true;
  }

  Future<void> _save(AccountState account) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            userId: account.session!.userId,
            fullName: _name.text,
            phone: _phone.text,
          );
      ref.read(sessionProvider.notifier).refresh();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      }
    } on ProfileFailure catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(profileFailureText(l10n, error.kind))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changeLocale(Locale locale, AccountState account) async {
    final l10n = AppLocalizations.of(context);
    await ref.read(localeControllerProvider.notifier).setLocale(locale);
    final userId = account.session?.userId;
    if (userId == null) return;
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(userId: userId, locale: locale.languageCode);
    } on ProfileFailure catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(profileFailureText(l10n, error.kind))),
        );
      }
    }
  }

  Future<void> _signOut() async {
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on AuthFailure {
      if (mounted) context.go(Routes.signIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.profileTitle,
      bottomBar: HomeBottomBar(
        index: 3,
        homeRoute: homeRouteForRole(
          ref.read(sessionProvider).value?.primaryRole,
        ),
      ),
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
      body: session.when(
        loading: () => LoadingView(message: l10n.commonLoading),
        error: (error, _) => ErrorView(
          message: error is ProfileFailure
              ? profileFailureText(l10n, error.kind)
              : l10n.errorUnexpected,
          retryLabel: l10n.commonRetry,
          onRetry: () => ref.invalidate(sessionProvider),
        ),
        data: (account) {
          _fill(account);
          final role = account.primaryRole;
          final currentLocale = ref.watch(localeControllerProvider);
          final themeMode = ref.watch(themeControllerProvider);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _ProfileHeader(
                name: account.profile?.fullName ?? '',
                role: role,
                email: account.session?.email,
              ),
              const SizedBox(height: 20),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _name,
                      decoration: InputDecoration(
                        labelText: l10n.profileFullName,
                      ),
                      validator: (value) =>
                          fieldError(l10n, validateFullName(value)),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: l10n.profilePhone,
                        hintText: l10n.authPhoneHint,
                      ),
                      validator: (value) =>
                          fieldError(l10n, validateOptionalPhone(value)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.alternate_email),
                title: Text(l10n.profileEmail),
                subtitle: Text(account.session?.email ?? '—'),
              ),
              if (role != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(l10n.profileRole),
                  subtitle: Text(roleText(l10n, role)),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _saving ? null : () => _save(account),
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.commonSave),
              ),
              const Divider(height: 40),
              Text(l10n.profileLanguage, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<Locale>(
                initialValue: currentLocale,
                decoration: const InputDecoration(),
                items: [
                  for (final locale in supportedLocales)
                    DropdownMenuItem(
                      value: locale,
                      child: Text(languageName(locale)),
                    ),
                ],
                onChanged: (locale) {
                  if (locale != null) _changeLocale(locale, account);
                },
              ),
              const SizedBox(height: 24),
              Text(l10n.profileTheme, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text(l10n.themeLight),
                    icon: const Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text(l10n.themeDark),
                    icon: const Icon(Icons.dark_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text(l10n.themeSystem),
                    icon: const Icon(Icons.brightness_auto_outlined),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) {
                  ref
                      .read(themeControllerProvider.notifier)
                      .setMode(selection.first);
                },
              ),
              const Divider(height: 40),
              OutlinedButton.icon(
                onPressed: _signOut,
                icon: const Icon(Icons.logout),
                label: Text(l10n.profileSignOut),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// رأس صفحة الحساب: غلاف أزرق + أفاتار بالحرف + الاسم والدور.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.name, required this.role, this.email});

  final String name;
  final UserRole? role;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final initial = name.trim().isEmpty ? '•' : name.trim().characters.first;

    return Column(
      children: [
        Container(
          height: 96,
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
          offset: const Offset(0, -34),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 38,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    initial,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(name, style: theme.textTheme.titleLarge),
              if (role != null)
                Text(
                  roleText(l10n, role!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (email != null && email!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  email!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
