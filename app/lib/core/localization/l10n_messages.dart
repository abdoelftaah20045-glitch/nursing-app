import '../../data/models/user_role.dart';
import '../../features/auth/validators.dart';
import '../../l10n/generated/app_localizations.dart';

/// ربط الأخطاء والدلائل بالنصوص المترجمة. لا نصوص مكتوبة داخل الشاشات.
String fieldErrorText(AppLocalizations l10n, FieldError error) =>
    switch (error) {
      FieldError.required => l10n.validationRequired,
      FieldError.invalidEmail => l10n.validationInvalidEmail,
      FieldError.passwordTooShort => l10n.validationPasswordTooShort,
      FieldError.invalidPhone => l10n.validationInvalidPhone,
      FieldError.tooLong => l10n.validationRequired,
    };

String roleText(AppLocalizations l10n, UserRole role) => switch (role) {
  UserRole.patient => l10n.rolePatient,
  UserRole.nurse => l10n.roleNurse,
  UserRole.agencyStaff => l10n.roleAgencyStaff,
  UserRole.hospitalStaff => l10n.roleHospitalStaff,
  UserRole.superAdmin => l10n.roleSuperAdmin,
};

String homeTitleText(AppLocalizations l10n, UserRole role) => switch (role) {
  UserRole.patient => l10n.homeTitlePatient,
  UserRole.nurse => l10n.homeTitleNurse,
  UserRole.agencyStaff => l10n.homeTitleAgency,
  UserRole.hospitalStaff => l10n.homeTitleHospital,
  UserRole.superAdmin => l10n.homeTitleAdmin,
};
