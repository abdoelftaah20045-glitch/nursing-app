import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import 'auth_messages.dart';
import 'validators.dart';

/// نوع رابط العودة كما يرسله Supabase في fragment الرابط.
enum AuthCallbackKind { confirmation, recovery, unknown }

AuthCallbackKind authCallbackKind(Uri uri) {
  final params = <String, String>{
    ...uri.queryParameters,
    ...Uri.splitQueryString(uri.fragment),
  };
  return switch (params['type']) {
    'signup' || 'email' || 'email_change' => AuthCallbackKind.confirmation,
    'recovery' => AuthCallbackKind.recovery,
    _ => AuthCallbackKind.unknown,
  };
}

/// هل هذا الرابط هو رابط العودة الخاص بالمصادقة؟
bool isAuthCallbackLink(Uri uri) =>
    uri.scheme == 'nursing' && uri.host == 'auth-callback';

/// شاشة استقبال رابط البريد: تأكيد حساب أو إعادة تعيين كلمة مرور.
/// التوكن يعالجه Supabase تلقائيًا؛ هنا ننتظر الجلسة ثم نعرض النتيجة.
class AuthCallbackPage extends ConsumerStatefulWidget {
  const AuthCallbackPage({super.key, this.kind = AuthCallbackKind.unknown});

  final AuthCallbackKind kind;

  @override
  ConsumerState<AuthCallbackPage> createState() => _AuthCallbackPageState();
}

class _AuthCallbackPageState extends ConsumerState<AuthCallbackPage> {
  Timer? _timeout;
  bool _timedOut = false;
  bool _done = false;

  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _passwordError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _timeout = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => _timedOut = true);
    });
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _savePassword() async {
    final l10n = AppLocalizations.of(context);
    if (validatePassword(_password.text) != null) {
      setState(() => _passwordError = l10n.errorWeakPassword);
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _passwordError = l10n.authPasswordMismatch);
      return;
    }
    setState(() {
      _busy = true;
      _passwordError = null;
    });
    try {
      await ref.read(authRepositoryProvider).updatePassword(_password.text);
      if (mounted) setState(() => _done = true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _passwordError = error is Exception
              ? authFailureText(l10n, authFailureKindOf(error))
              : l10n.errorUnexpected;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final signedIn = session.value?.isSignedIn ?? false;

    if (_done) {
      return _MessageScaffold(
        icon: Icons.check_circle_outline,
        title: l10n.authCallbackPasswordSaved,
        message: l10n.authCallbackPasswordSavedHint,
        primaryLabel: l10n.authCallbackGoHome,
        onPrimary: () => context.go(Routes.splash),
      );
    }

    if (widget.kind == AuthCallbackKind.recovery && signedIn) {
      return _MessageScaffold(
        icon: Icons.lock_reset_outlined,
        title: l10n.authCallbackNewPassword,
        message: l10n.authCallbackNewPasswordHint,
        content: Column(
          children: [
            TextField(
              controller: _password,
              obscureText: true,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              decoration: InputDecoration(labelText: l10n.authPasswordLabel),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirm,
              obscureText: true,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              decoration: InputDecoration(
                labelText: l10n.authPasswordConfirmLabel,
              ),
            ),
            if (_passwordError != null) ...[
              const SizedBox(height: 8),
              Text(
                _passwordError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
        primaryLabel: l10n.authPasswordSave,
        onPrimary: _busy ? null : _savePassword,
      );
    }

    if (signedIn) {
      return _MessageScaffold(
        icon: Icons.verified_outlined,
        title: l10n.authCallbackConfirmed,
        message: l10n.authCallbackConfirmedHint,
        primaryLabel: l10n.authCallbackGoHome,
        onPrimary: () => context.go(Routes.splash),
      );
    }

    if (_timedOut) {
      return _MessageScaffold(
        icon: Icons.error_outline,
        title: l10n.authCallbackFailed,
        message: l10n.authCallbackFailedHint,
        primaryLabel: l10n.authCallbackBackToSignIn,
        onPrimary: () => context.go(Routes.signIn),
      );
    }

    return _MessageScaffold(
      icon: Icons.hourglass_empty,
      title: l10n.authCallbackWorking,
      message: l10n.authCallbackWorkingHint,
      loading: true,
    );
  }
}

class _MessageScaffold extends StatelessWidget {
  const _MessageScaffold({
    required this.icon,
    required this.title,
    required this.message,
    this.content,
    this.primaryLabel,
    this.onPrimary,
    this.loading = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? content;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(icon, size: 56, color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (content != null) ...[
                    const SizedBox(height: 24),
                    content!,
                  ],
                  if (loading) ...[
                    const SizedBox(height: 24),
                    const Center(child: CircularProgressIndicator()),
                  ],
                  if (primaryLabel != null) ...[
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: onPrimary,
                        child: Text(primaryLabel!),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
