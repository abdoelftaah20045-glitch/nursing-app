// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Pflegedienstleistungen';

  @override
  String get commonLoading => 'Wird geladen…';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonContinue => 'Weiter';

  @override
  String get commonBack => 'Zurück';

  @override
  String get commonEmpty => 'Noch nichts vorhanden';

  @override
  String get commonOffline => 'Keine Internetverbindung';

  @override
  String get commonOfflineAction =>
      'Prüfe die Verbindung und versuche es erneut';

  @override
  String get authSignInTitle => 'Anmelden';

  @override
  String get authSignInSubtitle => 'Mit E-Mail und Passwort';

  @override
  String get authEmailLabel => 'E-Mail';

  @override
  String get authPasswordLabel => 'Passwort';

  @override
  String get authSignInAction => 'Anmelden';

  @override
  String get authSignUpLink => 'Neues Konto erstellen';

  @override
  String get authForgotPasswordLink => 'Passwort vergessen?';

  @override
  String get authSignUpTitle => 'Neues Konto';

  @override
  String get authSignUpSubtitle =>
      'Gib deine Daten ein und wähle einen Kontotyp';

  @override
  String get authFullNameLabel => 'Vollständiger Name';

  @override
  String get authPhoneLabel => 'Telefonnummer';

  @override
  String get authPhoneHint => 'Beispiel: +201234567890';

  @override
  String get authPhoneOptional =>
      'Optional. Nur für Kontakt, nicht für die Anmeldung';

  @override
  String get authAccountTypeLabel => 'Kontotyp';

  @override
  String get authAccountTypePatient => 'Patient oder Pflegeanfrage';

  @override
  String get authAccountTypeNurse => 'Pflegekraft';

  @override
  String get authSignUpAction => 'Konto erstellen';

  @override
  String get authHaveAccount => 'Schon ein Konto? Anmelden';

  @override
  String get authResetTitle => 'Passwort zurücksetzen';

  @override
  String get authResetSubtitle =>
      'Wir senden einen Link zum Zurücksetzen an deine E-Mail';

  @override
  String get authResetAction => 'Link senden';

  @override
  String get authResetSent =>
      'Wenn die E-Mail registriert ist, kommt der Link in wenigen Minuten';

  @override
  String get authConfirmEmailTitle => 'Bestätige deine E-Mail';

  @override
  String get authConfirmEmailBody =>
      'Wir haben eine Bestätigungs-E-Mail gesendet. Öffne den Link und melde dich an.';

  @override
  String get authPasswordMinHint => 'Mindestens 8 Zeichen';

  @override
  String get validationRequired => 'Dieses Feld ist erforderlich';

  @override
  String get validationInvalidEmail => 'Gib eine gültige E-Mail-Adresse ein';

  @override
  String get validationPasswordTooShort => 'Das Passwort ist zu kurz';

  @override
  String get validationInvalidPhone =>
      'Gib eine internationale Nummer mit + und Ländervorwahl ein';

  @override
  String get errorInvalidCredentials => 'E-Mail oder Passwort falsch';

  @override
  String get errorEmailNotConfirmed =>
      'E-Mail nicht bestätigt. Öffne zuerst den Link.';

  @override
  String get errorEmailInUse => 'Diese E-Mail ist bereits registriert';

  @override
  String get errorWeakPassword =>
      'Schwaches Passwort. Nutze mindestens 8 Zeichen.';

  @override
  String get errorRateLimited => 'Zu viele Versuche. Warte einen Moment.';

  @override
  String get errorNetwork => 'Server nicht erreichbar. Prüfe die Verbindung.';

  @override
  String get errorUnexpected => 'Etwas ist schiefgelaufen';

  @override
  String get errorNoRole => 'Deinem Konto ist noch keine Rolle zugeordnet';

  @override
  String get errorUnsupportedRole =>
      'Diese Rolle wird in dieser Version nicht unterstützt';

  @override
  String get errorConfigMissing =>
      'Die Serverkonfiguration fehlt in diesem Build';

  @override
  String get rolePatient => 'Patient';

  @override
  String get roleNurse => 'Pflegekraft';

  @override
  String get roleAgencyStaff => 'Personal einer Pflegeagentur';

  @override
  String get roleHospitalStaff => 'Krankenhauspersonal';

  @override
  String get roleSuperAdmin => 'Plattform-Administrator';

  @override
  String get homeTitlePatient => 'Pflegekraft finden';

  @override
  String get homeTitleNurse => 'Meine Anfragen';

  @override
  String get homeTitleAgency => 'Agentur-Übersicht';

  @override
  String get homeTitleHospital => 'Krankenhaus-Übersicht';

  @override
  String get homeTitleAdmin => 'Plattformverwaltung';

  @override
  String homeWelcome(String name) {
    return 'Willkommen, $name';
  }

  @override
  String get homePlaceholderNotice =>
      'Dieser Bildschirm ist die Basis der nächsten Phase: Buchungen kommen hier hinzu.';

  @override
  String get homeEmptyBookings => 'Noch keine Buchungen';

  @override
  String get profileTitle => 'Mein Konto';

  @override
  String get profileFullName => 'Vollständiger Name';

  @override
  String get profilePhone => 'Telefonnummer';

  @override
  String get profileEmail => 'E-Mail';

  @override
  String get profileRole => 'Rolle';

  @override
  String get profileLanguage => 'Sprache';

  @override
  String get profileTheme => 'Darstellung';

  @override
  String get profileSignOut => 'Abmelden';

  @override
  String get profileSaved => 'Gespeichert';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get splashLoading => 'Konto wird geprüft…';

  @override
  String get unsupportedTitle => 'Konto nicht eingerichtet';

  @override
  String get unsupportedBody =>
      'Kontaktiere die Verwaltung, um deine Rolle zu aktivieren.';
}
