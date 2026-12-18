import '../../core/localization/l10n_messages.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import 'validators.dart';

String authFailureText(AppLocalizations l10n, AuthFailureKind kind) =>
    switch (kind) {
      AuthFailureKind.invalidCredentials => l10n.errorInvalidCredentials,
      AuthFailureKind.emailNotConfirmed => l10n.errorEmailNotConfirmed,
      AuthFailureKind.emailInUse => l10n.errorEmailInUse,
      AuthFailureKind.emailInvalid => l10n.errorEmailInvalid,
      AuthFailureKind.invalidPhone => l10n.errorPhoneInvalid,
      AuthFailureKind.signupDisabled => l10n.errorSignupDisabled,
      AuthFailureKind.weakPassword => l10n.errorWeakPassword,
      AuthFailureKind.rateLimited => l10n.errorRateLimited,
      AuthFailureKind.network => l10n.errorNetwork,
      AuthFailureKind.serverError => l10n.errorServer,
      AuthFailureKind.unknown => l10n.errorUnexpected,
    };

/// يستخرج نوع الفشل من أي استثناء مصادقة، وغير المصادقة يُعتبر غير معروف.
AuthFailureKind authFailureKindOf(Object error) =>
    error is AuthFailure ? error.kind : AuthFailureKind.unknown;

String profileFailureText(AppLocalizations l10n, ProfileFailureKind kind) =>
    switch (kind) {
      ProfileFailureKind.network => l10n.errorNetwork,
      ProfileFailureKind.notFound => l10n.errorNoRole,
      ProfileFailureKind.unknown => l10n.errorUnexpected,
    };

/// يستخدمه حقل الإدخال لعرض الخطأ المترجم.
String? fieldError(AppLocalizations l10n, FieldError? error) =>
    error == null ? null : fieldErrorText(l10n, error);
