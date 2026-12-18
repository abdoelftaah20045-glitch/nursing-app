// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Services de soins infirmiers';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonEmpty => 'Rien pour le moment';

  @override
  String get commonOffline => 'Pas de connexion Internet';

  @override
  String get commonOfflineAction => 'Vérifiez votre connexion et réessayez';

  @override
  String get authSignInTitle => 'Connexion';

  @override
  String get authSignInSubtitle => 'Avec votre e-mail et votre mot de passe';

  @override
  String get authEmailLabel => 'E-mail';

  @override
  String get authPasswordLabel => 'Mot de passe';

  @override
  String get authSignInAction => 'Se connecter';

  @override
  String get authSignUpLink => 'Créer un compte';

  @override
  String get authForgotPasswordLink => 'Mot de passe oublié ?';

  @override
  String get authSignUpTitle => 'Nouveau compte';

  @override
  String get authSignUpSubtitle =>
      'Saisissez vos informations et choisissez un type de compte';

  @override
  String get authFullNameLabel => 'Nom complet';

  @override
  String get authPhoneLabel => 'Numéro de téléphone';

  @override
  String get authPhoneHint => 'Exemple : +201234567890';

  @override
  String get authPhoneOptional =>
      'Facultatif. Utilisé uniquement pour le contact, pas pour la connexion';

  @override
  String get authAccountTypeLabel => 'Type de compte';

  @override
  String get authAccountTypePatient => 'Patient ou demandeur de soins';

  @override
  String get authAccountTypeNurse => 'Infirmier';

  @override
  String get authSignUpAction => 'Créer le compte';

  @override
  String get authHaveAccount => 'Vous avez déjà un compte ? Connectez-vous';

  @override
  String get authResetTitle => 'Réinitialiser le mot de passe';

  @override
  String get authResetSubtitle =>
      'Nous enverrons un lien de réinitialisation à votre e-mail';

  @override
  String get authResetAction => 'Envoyer le lien';

  @override
  String get authResetSent =>
      'Si l\'e-mail est enregistré, un lien arrivera dans quelques minutes';

  @override
  String get authConfirmEmailTitle => 'Confirmez votre e-mail';

  @override
  String get authConfirmEmailBody =>
      'Nous avons envoyé un e-mail de confirmation. Ouvrez le lien, puis connectez-vous.';

  @override
  String get authPasswordMinHint => 'Au moins 8 caractères';

  @override
  String get validationRequired => 'Ce champ est obligatoire';

  @override
  String get validationInvalidEmail => 'Saisissez une adresse e-mail valide';

  @override
  String get validationPasswordTooShort => 'Le mot de passe est trop court';

  @override
  String get validationInvalidPhone =>
      'Saisissez un numéro international commençant par + et l\'indicatif';

  @override
  String get errorInvalidCredentials => 'E-mail ou mot de passe incorrect';

  @override
  String get errorEmailNotConfirmed =>
      'E-mail non confirmé. Ouvrez d\'abord le lien de confirmation.';

  @override
  String get errorEmailInUse => 'Cet e-mail est déjà enregistré';

  @override
  String get errorWeakPassword =>
      'Mot de passe faible. Utilisez au moins 8 caractères.';

  @override
  String get errorRateLimited => 'Trop de tentatives. Attendez un instant.';

  @override
  String get errorNetwork =>
      'Impossible de joindre le serveur. Vérifiez la connexion.';

  @override
  String get errorUnexpected => 'Une erreur est survenue';

  @override
  String get errorNoRole => 'Aucun rôle n\'est encore lié à votre compte';

  @override
  String get errorUnsupportedRole =>
      'Ce rôle n\'est pas pris en charge dans cette version';

  @override
  String get errorConfigMissing =>
      'La configuration du serveur manque dans cette version';

  @override
  String get rolePatient => 'Patient';

  @override
  String get roleNurse => 'Infirmier';

  @override
  String get roleAgencyStaff => 'Personnel d\'agence';

  @override
  String get roleHospitalStaff => 'Personnel hospitalier';

  @override
  String get roleSuperAdmin => 'Administrateur de la plateforme';

  @override
  String get homeTitlePatient => 'Trouver un infirmier';

  @override
  String get homeTitleNurse => 'Mes demandes';

  @override
  String get homeTitleAgency => 'Tableau de l\'agence';

  @override
  String get homeTitleHospital => 'Tableau de l\'hôpital';

  @override
  String get homeTitleAdmin => 'Administration de la plateforme';

  @override
  String homeWelcome(String name) {
    return 'Bienvenue, $name';
  }

  @override
  String get homePlaceholderNotice =>
      'Cet écran est la base de la phase suivante : la réservation s\'y ajoutera.';

  @override
  String get homeEmptyBookings => 'Aucune réservation pour le moment';

  @override
  String get profileTitle => 'Mon compte';

  @override
  String get profileFullName => 'Nom complet';

  @override
  String get profilePhone => 'Numéro de téléphone';

  @override
  String get profileEmail => 'E-mail';

  @override
  String get profileRole => 'Rôle';

  @override
  String get profileLanguage => 'Langue';

  @override
  String get profileTheme => 'Apparence';

  @override
  String get profileSignOut => 'Se déconnecter';

  @override
  String get profileSaved => 'Enregistré';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get splashLoading => 'Vérification du compte…';

  @override
  String get unsupportedTitle => 'Compte non configuré';

  @override
  String get unsupportedBody =>
      'Contactez l\'administration pour activer votre rôle.';

  @override
  String get onboardingTitle => 'Complétez votre profil';

  @override
  String get onboardingSubtitle =>
      'Ces informations nous permettent de savoir qui contacter et où envoyer l\'infirmier.';

  @override
  String get onboardingNurseNote =>
      'Vos informations professionnelles (licence, diplômes, documents) viennent ensuite dans votre compte.';

  @override
  String get onboardingAction => 'Enregistrer et continuer';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsAccount => 'Détails du compte';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsHelp => 'Aide et support';

  @override
  String get settingsVersion => 'Version';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'Aucune notification';

  @override
  String get notificationsMarkAllRead => 'Tout marquer comme lu';

  @override
  String get notificationsUnread => 'Non lu';

  @override
  String get supportTitle => 'Aide et support';

  @override
  String get supportIntro =>
      'Décrivez votre problème, nous le recevrons. N\'incluez pas de détails médicaux sensibles.';

  @override
  String get supportSubject => 'Sujet';

  @override
  String get supportDescription => 'Détails';

  @override
  String get supportCategory => 'Type';

  @override
  String get supportSubmit => 'Envoyer';

  @override
  String get supportSent =>
      'Nous avons reçu votre demande. Nous vous contacterons.';

  @override
  String get categoryServiceQuality => 'Qualité du service';

  @override
  String get categorySafety => 'Sécurité';

  @override
  String get categoryBilling => 'Facturation';

  @override
  String get categoryConduct => 'Conduite';

  @override
  String get categoryTechnical => 'Problème technique';

  @override
  String get categoryOther => 'Autre';

  @override
  String get accountBlockedTitle => 'Compte suspendu';

  @override
  String get accountBlockedBody =>
      'Contactez l\'administration pour en savoir plus.';

  @override
  String get notificationBookingRequested => 'Nouvelle demande de réservation';

  @override
  String get notificationBookingConfirmed => 'Réservation confirmée';

  @override
  String get notificationBookingCancelled => 'Réservation annulée';

  @override
  String get notificationBookingCompleted => 'Service terminé';

  @override
  String get notificationAccountVerified => 'Votre compte est vérifié';
}
