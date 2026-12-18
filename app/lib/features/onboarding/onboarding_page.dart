import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/l10n_messages.dart';
import '../../core/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/account.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/profile_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_messages.dart';
import '../auth/validators.dart';
import '../session/session_controller.dart';

/// استكمال الملف الشخصي بعد أول دخول، بمحتوى يختلف حسب الدور.
/// بيانات الممرض المهنية تُستكمل في مرحلة لاحقة من داخل حسابه.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _filled = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _fill(AccountState account) {
    if (_filled) return;
    _name.text = account.profile?.fullName ?? '';
    _phone.text = account.profile?.phone ?? '';
    _filled = true;
  }

  Future<void> _save(AccountState account) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            userId: account.session!.userId,
            fullName: _name.text,
            phone: normalizePhone(_phone.text),
          );
      ref.read(sessionProvider.notifier).refresh();
    } on ProfileFailure catch (failure) {
      if (mounted) {
        setState(() => _error = profileFailureText(l10n, failure.kind));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.onboardingTitle)),
      body: session.when(
        loading: () => LoadingView(message: l10n.commonLoading),
        error: (error, _) => ErrorView(
          message: l10n.errorUnexpected,
          retryLabel: l10n.commonRetry,
          onRetry: () => ref.invalidate(sessionProvider),
        ),
        data: (account) {
          _fill(account);
          final role = account.primaryRole;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.onboardingSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _name,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.authFullNameLabel,
                          ),
                          validator: (value) =>
                              fieldError(l10n, validateFullName(value)),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _phone,
                          keyboardType: TextInputType.phone,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.left,
                          decoration: InputDecoration(
                            labelText: l10n.authPhoneLabel,
                            hintText: l10n.authPhoneHint,
                            helperText: l10n.authPhoneOptional,
                            helperMaxLines: 2,
                          ),
                          validator: (value) =>
                              fieldError(l10n, validateOptionalPhone(value)),
                        ),
                        if (role == UserRole.nurse) ...[
                          const SizedBox(height: 16),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.workspace_premium_outlined,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(l10n.onboardingNurseNote),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            _error!,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ],
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _saving ? null : () => _save(account),
                          child: _saving
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l10n.onboardingAction),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _saving
                              ? null
                              : () =>
                                    ref.read(authRepositoryProvider).signOut(),
                          child: Text(l10n.profileSignOut),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          role == null
                              ? l10n.errorNoRole
                              : roleText(l10n, role),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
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
