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
  String get authTagline => 'Vertrauensvolle Pflege zu Hause';

  @override
  String get demoModeBanner => 'Demo-Version — nur Beispieldaten';

  @override
  String get authTermsNote =>
      'Wenn du fortfährst, stimmst du den Nutzungsbedingungen und der Datenschutzerklärung zu.';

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
  String get errorRateLimited =>
      'Zu viele Versuche gerade, die Anfrage wurde nicht ausgeführt. Versuche es gleich noch einmal.';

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
  String get navHome => 'Start';

  @override
  String get homeCtaTitle => 'Jetzt eine Pflegekraft?';

  @override
  String get homeCtaSubtitle =>
      'Eine geprüfte Pflegekraft kommt zu dir, zur gewählten Zeit, mit klarem Preis vor der Buchung.';

  @override
  String get homeCtaAction => 'Pflegekraft anfragen';

  @override
  String get homeShortcutHomeNursing => 'Häusliche Pflege';

  @override
  String get homeShortcutInjections => 'Injektionen';

  @override
  String get homeShortcutInstitutions => 'Einrichtungen';

  @override
  String get homeShortcutBookings => 'Meine Buchungen';

  @override
  String get homeNextVisitTitle => 'Dein nächster Besuch';

  @override
  String get homeNextVisitEmpty =>
      'Kein kommender Besuch. Buche, wenn du einen brauchst.';

  @override
  String get homeTrackNote =>
      'Die Besuchsverfolgung erscheint nur während eines bestätigten Besuchs.';

  @override
  String get homeViewBooking => 'Buchungsdetails';

  @override
  String get homeHealthTipTitle => 'Gesundheitstipp';

  @override
  String get homePopularServices => 'Beliebte Leistungen';

  @override
  String get homeAvailableNurses => 'Jetzt verfügbare Pflegekräfte';

  @override
  String get homeAvailableNursesEmpty =>
      'Derzeit ist keine Pflegekraft buchbar. Versuch es später über die Suche.';

  @override
  String get homeRepeatBookings => 'Vergangenen Besuch erneut buchen';

  @override
  String get homeSeeAll => 'Alle';

  @override
  String homeFromPrice(Object price) {
    return 'ab $price';
  }

  @override
  String get homeTrustedInstitutions => 'Geprüfte Einrichtungen';

  @override
  String get homeInstitutionsEmpty =>
      'Noch keine geprüften Einrichtungen im Verzeichnis.';

  @override
  String homeNursesCount(Object count) {
    return '$count Pflegekräfte';
  }

  @override
  String get homeHealthFileReady => 'Deine Gesundheitsakte ist bereit';

  @override
  String get homeHealthFileReadyHint =>
      'Die Pflegekraft sieht die wichtigen Felder erst nach Annahme der Buchung.';

  @override
  String get homeHealthFileMissing => 'Vervollständige deine Gesundheitsakte';

  @override
  String get homeHealthFileMissingHint =>
      'Blutgruppe und Allergien helfen der Pflegekraft bei einer sichereren Entscheidung.';

  @override
  String get homeHealthTipBody =>
      'Trink über den Tag genug Wasser, geh 30 Minuten spazieren und miss Blutdruck und Zucker immer zur gleichen Zeit, damit die Werte vergleichbar sind.';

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

  @override
  String get onboardingTitle => 'Vervollständige dein Profil';

  @override
  String get onboardingSubtitle =>
      'Wir brauchen diese Angaben, um zu wissen, wen wir kontaktieren und wohin wir die Pflegekraft schicken.';

  @override
  String get onboardingNurseNote =>
      'Deine beruflichen Angaben (Lizenz, Nachweise, Dokumente) folgen als Nächstes in deinem Konto.';

  @override
  String get onboardingAction => 'Speichern und weiter';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsAccount => 'Kontodetails';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get settingsHelp => 'Hilfe und Support';

  @override
  String get settingsVersion => 'Version';

  @override
  String get notificationsTitle => 'Benachrichtigungen';

  @override
  String get notificationsEmpty => 'Keine Benachrichtigungen';

  @override
  String get notificationsMarkAllRead => 'Alle als gelesen markieren';

  @override
  String get notificationsUnread => 'Ungelesen';

  @override
  String get supportTitle => 'Hilfe und Support';

  @override
  String get supportIntro =>
      'Beschreibe dein Problem, wir erhalten es. Keine sensiblen medizinischen Angaben.';

  @override
  String get supportSubject => 'Betreff';

  @override
  String get supportDescription => 'Details';

  @override
  String get supportCategory => 'Art';

  @override
  String get supportSubmit => 'Senden';

  @override
  String get supportSent => 'Wir haben deine Anfrage erhalten und melden uns.';

  @override
  String get categoryServiceQuality => 'Servicequalität';

  @override
  String get categorySafety => 'Sicherheit';

  @override
  String get categoryBilling => 'Abrechnung';

  @override
  String get categoryConduct => 'Verhalten';

  @override
  String get categoryTechnical => 'Technisches Problem';

  @override
  String get categoryOther => 'Sonstiges';

  @override
  String get accountBlockedTitle => 'Konto gesperrt';

  @override
  String get accountBlockedBody =>
      'Kontaktiere die Verwaltung, um den Grund zu erfahren.';

  @override
  String get notificationBookingRequested => 'Neue Buchungsanfrage';

  @override
  String get notificationBookingConfirmed => 'Buchung bestätigt';

  @override
  String get notificationBookingCancelled => 'Buchung storniert';

  @override
  String get notificationBookingCompleted => 'Leistung abgeschlossen';

  @override
  String get notificationAccountVerified => 'Dein Konto ist verifiziert';

  @override
  String get patientMedicalTitle => 'Meine Gesundheitsdaten';

  @override
  String get medicalConsentTitle => 'Weitergabe medizinischer Daten';

  @override
  String get medicalConsentBody =>
      'Ohne deine Zustimmung sieht die Pflegekraft nur deinen Namen und Termin.';

  @override
  String get medicalConsentSwitch =>
      'Ich stimme der Weitergabe meiner medizinischen Daten an die Pflegekraft zu';

  @override
  String get medicalSectionTitle => 'Medizinische Angaben';

  @override
  String get fieldDateOfBirth => 'Geburtsdatum';

  @override
  String get fieldGender => 'Geschlecht';

  @override
  String get genderFemale => 'Weiblich';

  @override
  String get genderMale => 'Männlich';

  @override
  String get genderUnspecified => 'Nicht angegeben';

  @override
  String get fieldBloodType => 'Blutgruppe';

  @override
  String get fieldAllergies => 'Allergien';

  @override
  String get fieldChronic => 'Chronische Erkrankungen';

  @override
  String get fieldMedications => 'Aktuelle Medikamente';

  @override
  String get fieldMobility => 'Mobilitätshinweise';

  @override
  String get fieldNotesForProvider => 'Hinweise für die Pflegekraft';

  @override
  String get fieldEmergencyName => 'Name des Notfallkontakts';

  @override
  String get fieldEmergencyPhone => 'Notfalltelefon';

  @override
  String get addressesTitle => 'Einsatzadressen';

  @override
  String get addressEmpty => 'Noch keine Adressen';

  @override
  String get addressAdd => 'Adresse hinzufügen';

  @override
  String get addressLabel => 'Bezeichnung';

  @override
  String get addressLine => 'Adresse';

  @override
  String get addressCity => 'Stadt';

  @override
  String get addressDistrict => 'Bezirk';

  @override
  String get addressAccessNotes => 'Zugangshinweise';

  @override
  String get addressDefault => 'Als Standardadresse festlegen';

  @override
  String get addressDelete => 'Löschen';

  @override
  String get bookingsTitle => 'Meine Buchungen';

  @override
  String get bookingsUpcoming => 'Anstehend';

  @override
  String get bookingsHistory => 'Verlauf';

  @override
  String get bookingsEmpty => 'Keine Buchungen';

  @override
  String get bookingStatusRequested => 'Wartet auf Bestätigung';

  @override
  String get bookingStatusConfirmed => 'Bestätigt';

  @override
  String get bookingStatusInProgress => 'Läuft';

  @override
  String get bookingStatusCompleted => 'Abgeschlossen';

  @override
  String get reviewsAction => 'Besuch bewerten';

  @override
  String get reviewsDialogTitle => 'Besuch bewerten';

  @override
  String get reviewsComment => 'Anmerkungen (optional)';

  @override
  String get reviewsSaved => 'Bewertung gesendet, danke';

  @override
  String reviewsYourRating(Object rating) {
    return 'Bewertung $rating von 5';
  }

  @override
  String get bookingStatusCancelled => 'Storniert';

  @override
  String get bookingStatusDeclined => 'Abgelehnt';

  @override
  String get bookingStatusNoShow => 'Nicht erschienen';

  @override
  String get bookingTypeImmediate => 'Sofort';

  @override
  String get bookingTypeScheduled => 'Geplant';

  @override
  String get bookingTypeShift => 'Schicht';

  @override
  String get bookingTypeRecurring => 'Wiederkehrend';

  @override
  String get patientHomeRequestService => 'Pflege anfordern';

  @override
  String get patientHomeRequestServiceBody =>
      'Wähle Leistung, Zeit und Ort aus dem Katalog.';

  @override
  String get patientHomeHealthProfile => 'Meine Gesundheitsdaten';

  @override
  String get nurseProfileTitle => 'Mein berufliches Profil';

  @override
  String get nurseVerifiedBadge => 'Geprüft';

  @override
  String get nursePendingBadge => 'Prüfung läuft';

  @override
  String get nurseStatYears => 'Jahre Erfahrung';

  @override
  String get nurseStatServices => 'Leistungen';

  @override
  String get nurseStatCredentials => 'Qualifikationen';

  @override
  String get nurseNoProviderTitle => 'Noch kein berufliches Profil';

  @override
  String get nurseNoProviderBody =>
      'Dieses Konto ist keiner Pflegekraft zugeordnet. Kontaktiere die Verwaltung.';

  @override
  String get verificationVerified => 'Verifiziert';

  @override
  String get verificationPending => 'Verifizierung ausstehend';

  @override
  String get verificationHint =>
      'Die Verwaltung prüft deine Nachweise und Dokumente.';

  @override
  String get fieldYearsExperience => 'Berufserfahrung in Jahren';

  @override
  String get fieldAbout => 'Über dich';

  @override
  String get fieldServiceRadius => 'Einsatzradius (km)';

  @override
  String get fieldHomeVisits => 'Hausbesuche';

  @override
  String get fieldCenterVisits => 'Besuche im Zentrum';

  @override
  String get credentialsTitle => 'Nachweise und Lizenzen';

  @override
  String get credentialsAdd => 'Nachweis hinzufügen';

  @override
  String get credentialsEmpty => 'Noch keine Nachweise';

  @override
  String get credentialTitle => 'Bezeichnung';

  @override
  String get credentialIssuer => 'Ausgestellt von';

  @override
  String get credentialReference => 'Referenznummer';

  @override
  String get nurseServicesTitle => 'Meine Leistungen und Preise';

  @override
  String get nurseServicesEmpty => 'Noch keine Leistungen verknüpft';

  @override
  String get serviceApproved => 'Freigegeben';

  @override
  String get servicePending => 'Wartet auf Freigabe';

  @override
  String get serviceRejected => 'Abgelehnt';

  @override
  String get serviceSuspended => 'Ausgesetzt';

  @override
  String get priceTitle => 'Preis der Leistung';

  @override
  String get priceAmount => 'Preis (EGP)';

  @override
  String get priceEdit => 'Preis ändern';

  @override
  String get priceNotSet => 'Noch kein Preis';

  @override
  String get nurseEarningsTitle => 'Meine Einnahmen';

  @override
  String get nurseEarningsBody =>
      'Dein Netto-Betrag aus abgeschlossenen Leistungen nach Provision.';

  @override
  String get nurseEarningsEmpty => 'Noch keine abgeschlossenen Leistungen';

  @override
  String get bookingAccept => 'Annehmen';

  @override
  String get bookingDecline => 'Ablehnen';

  @override
  String get bookingStart => 'Leistung starten';

  @override
  String get bookingComplete => 'Leistung abschließen';

  @override
  String get nurseAvatarChange => 'Foto ändern';

  @override
  String get nurseAvatarGallery => 'Aus der Galerie';

  @override
  String get nurseAvatarCamera => 'Mit der Kamera';

  @override
  String get nurseAvatarUpdated => 'Dein Foto wurde aktualisiert';

  @override
  String get nurseAvatarUploadFailed =>
      'Foto konnte nicht hochgeladen werden, bitte erneut versuchen';

  @override
  String get availabilityTitle => 'Arbeitszeiten';

  @override
  String get availabilityHint =>
      'Die Zeiten, in denen du jede Woche Buchungen annimmst.';

  @override
  String get availabilityEmpty => 'Noch keine Arbeitszeiten festgelegt';

  @override
  String get availabilityAdd => 'Zeit hinzufügen';

  @override
  String get availabilityDelete => 'Zeit löschen';

  @override
  String get availabilityWeekday => 'Tag';

  @override
  String get availabilitySaved => 'Arbeitszeit gespeichert';

  @override
  String get availabilityDeleted => 'Arbeitszeit gelöscht';

  @override
  String get availabilityInvalidWindow =>
      'Die Endzeit muss nach der Startzeit liegen';

  @override
  String get fieldFrom => 'Von';

  @override
  String get fieldTo => 'Bis';

  @override
  String get weekdaySunday => 'Sonntag';

  @override
  String get weekdayMonday => 'Montag';

  @override
  String get weekdayTuesday => 'Dienstag';

  @override
  String get weekdayWednesday => 'Mittwoch';

  @override
  String get weekdayThursday => 'Donnerstag';

  @override
  String get weekdayFriday => 'Freitag';

  @override
  String get weekdaySaturday => 'Samstag';

  @override
  String get credentialDocument => 'Dokumentfoto anhängen';

  @override
  String get credentialDocumentReady => 'Dokumentfoto ausgewählt';

  @override
  String get credentialDocumentFailed =>
      'Dokument konnte nicht angehängt werden';

  @override
  String get institutionRegisterTitle => 'Einrichtung registrieren';

  @override
  String get institutionRegisterIntro =>
      'Fülle die Daten deiner Einrichtung aus. Sie bleibt ausstehend, bis ein Admin sie freigibt.';

  @override
  String get institutionName => 'Name der Einrichtung';

  @override
  String get institutionType => 'Typ';

  @override
  String get institutionTypeAgency => 'Pflegeagentur';

  @override
  String get institutionTypeHospital => 'Krankenhaus';

  @override
  String get institutionContactEmail => 'Kontakt-E-Mail';

  @override
  String get institutionContactPhone => 'Kontakttelefon';

  @override
  String get institutionCity => 'Stadt';

  @override
  String get institutionAddress => 'Adresse';

  @override
  String get institutionRegistered =>
      'Registrierung gesendet, wartet auf Freigabe';

  @override
  String get institutionEntryNone =>
      'Dein Konto ist noch keiner Einrichtung zugeordnet';

  @override
  String get institutionProfileTitle => 'Einrichtungsprofil';

  @override
  String get institutionStatusPending =>
      'Wartet auf Freigabe durch die Verwaltung';

  @override
  String get institutionStatusActive => 'Freigegeben';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get institutionBranches => 'Filialen';

  @override
  String get institutionBranchesEmpty => 'Noch keine Filialen';

  @override
  String get institutionAddBranch => 'Filiale hinzufügen';

  @override
  String get institutionBranchName => 'Name der Filiale';

  @override
  String get institutionTeam => 'Team';

  @override
  String get institutionTeamEmpty => 'Noch keine weiteren Mitarbeitenden';

  @override
  String get institutionAddStaff => 'Mitarbeitende hinzufügen';

  @override
  String get institutionStaffEmail => 'E-Mail der Mitarbeitenden';

  @override
  String get institutionStaffRole => 'Rolle';

  @override
  String get institutionStaffTitle => 'Position';

  @override
  String get institutionStaffAdded => 'Mitarbeitende hinzugefügt';

  @override
  String get institutionStaffRemoved => 'Mitarbeitende entfernt';

  @override
  String get institutionStaffEmailUnknown =>
      'Mit dieser E-Mail ist kein Konto registriert';

  @override
  String get institutionLastStaff =>
      'Die letzte Person im Team kann nicht entfernt werden';

  @override
  String get institutionRoleOwner => 'Inhaber';

  @override
  String get institutionShifts => 'Schichten';

  @override
  String get institutionShiftsEmpty => 'Noch keine Schichten';

  @override
  String get institutionAddShift => 'Schicht hinzufügen';

  @override
  String get institutionShiftStaff => 'Mitarbeitende Person';

  @override
  String get institutionShiftStart => 'Von';

  @override
  String get institutionShiftEnd => 'Bis';

  @override
  String get institutionCancelShift => 'Schicht absagen';

  @override
  String get institutionShiftCancelled => 'Abgesagt';

  @override
  String get institutionRequests => 'Serviceanfragen';

  @override
  String get institutionRequestsEmpty => 'Keine Serviceanfragen';

  @override
  String get institutionAssignNurse => 'Pflegekraft zuweisen';

  @override
  String get institutionNursesEmpty =>
      'Dieser Einrichtung sind keine Pflegekräfte zugewiesen';

  @override
  String get institutionRequestAssigned => 'Anfrage zugewiesen';

  @override
  String get institutionAssignBooking => 'Buchung zuweisen';

  @override
  String get institutionAssignBookingIntro =>
      'Wähle aus deinem Team, wer diese Buchung betreut. Tracking-Punkte und Akte öffnen sich nur für die zugewiesene Person.';

  @override
  String institutionAssignedTo(Object name) {
    return 'Zugewiesen an $name';
  }

  @override
  String get institutionUnassigned => 'Nicht zugewiesen';

  @override
  String get institutionAssignSaved => 'Zuweisung gespeichert';

  @override
  String get institutionSuggestNurse => 'Pflegekraft vorschlagen';

  @override
  String get institutionSuggestEmpty =>
      'Derzeit keine passende Pflegekraft für diese Anfrage';

  @override
  String get institutionRequestNew => 'Neu';

  @override
  String get institutionRequestAssignedStatus => 'Zugewiesen';

  @override
  String get institutionRequestScheduled => 'Geplant';

  @override
  String get institutionRequestCompleted => 'Abgeschlossen';

  @override
  String get institutionRequestCancelled => 'Storniert';

  @override
  String get institutionBookings => 'Buchungen der Einrichtung';

  @override
  String get institutionBookingsEmpty =>
      'Keine Buchungen für diese Einrichtung';

  @override
  String get catalogTitle => 'Leistungen';

  @override
  String get catalogSearchHint => 'Leistung suchen';

  @override
  String get catalogEmpty => 'Keine passenden Leistungen';

  @override
  String get catalogAllCategories => 'Alle';

  @override
  String get serviceDuration => 'Voraussichtliche Dauer';

  @override
  String serviceMinutes(Object count) {
    return '$count Minuten';
  }

  @override
  String get serviceSupplies => 'Vom Patienten bereitgestellte Materialien';

  @override
  String get serviceLocations => 'Ort der Leistung';

  @override
  String get serviceRequiresDocument => 'Erfordert ein medizinisches Dokument';

  @override
  String get serviceCredential => 'Erforderliche Qualifikation';

  @override
  String get serviceNoDescription => 'Keine Beschreibung für diese Leistung';

  @override
  String get locationHome => 'Zuhause';

  @override
  String get locationCenter => 'Zentrum';

  @override
  String get locationHospital => 'Krankenhaus';

  @override
  String get searchTitle => 'Pflegekraft finden';

  @override
  String get searchFindNurse => 'Pflegekraft für diese Leistung finden';

  @override
  String get searchSortLabel => 'Sortierung';

  @override
  String get searchSortBest => 'Beste Übereinstimmung';

  @override
  String get searchSortPrice => 'Niedrigster Preis';

  @override
  String get searchSortRating => 'Höchste Bewertung';

  @override
  String get searchMinRating => 'Mindestbewertung';

  @override
  String get searchRatingAny => 'Beliebige Bewertung';

  @override
  String get searchEmpty => 'Keine Pflegekraft passt zu diesen Filtern';

  @override
  String searchRatingValue(Object count, Object rating) {
    return 'Bewertung $rating ($count Rezensionen)';
  }

  @override
  String get reasonVerified => 'Verifiziert';

  @override
  String get reasonAvailability => 'Hat verfügbare Zeiten';

  @override
  String get searchBookAction => 'Besuch buchen';

  @override
  String searchResultsCount(Object count) {
    return '$count Pflegekräfte verfügbar';
  }

  @override
  String get searchViewProfile => 'Vollständiges Profil';

  @override
  String get nursePublicTitle => 'Pflegekraft-Profil';

  @override
  String get nursePublicBook => 'Besuch buchen';

  @override
  String get nursePublicMissing => 'Dieser Anbieter ist nicht verfügbar';

  @override
  String get nursePublicAbout => 'Über';

  @override
  String get nursePublicCredentials => 'Zertifikate und Kurse';

  @override
  String get nursePublicServices => 'Leistungen und Preise';

  @override
  String get nursePublicArea => 'Einsatzgebiete';

  @override
  String get nursePublicAreaNote =>
      'Nur ungefähre Gebiete — keine genaue Adresse, kein Live-Standort.';

  @override
  String get nursePublicReviews => 'Patientenbewertungen';

  @override
  String get nursePublicYears => 'Jahre Erfahrung';

  @override
  String get nursePublicVisits => 'Abgeschlossene Besuche';

  @override
  String get nursePublicResponse => 'Ø Antwortzeit';

  @override
  String nursePublicMinutes(Object minutes) {
    return '$minutes Min.';
  }

  @override
  String get nursePublicVerified => 'Geprüft';

  @override
  String get nursePublicPending => 'Ausstehend';

  @override
  String get nursePublicAskPrice => 'Preis erfragen';

  @override
  String get earningsTitle => 'Abrechnung';

  @override
  String get earningsTotal => 'Netto-Gesamtsumme';

  @override
  String earningsCompletedCount(Object count) {
    return '$count abgeschlossene Besuche';
  }

  @override
  String get earningsEmpty => 'Noch keine abgeschlossenen Besuche';

  @override
  String get bookingCreateTitle => 'Besuch buchen';

  @override
  String get bookingCreateService => 'Leistung';

  @override
  String get bookingCreateTime => 'Zeit';

  @override
  String get bookingCreateSlotsHint =>
      'Freie Zeiten der Pflegekraft — wähle eine oder eine andere Zeit';

  @override
  String get bookingCreateAddress => 'Adresse';

  @override
  String get bookingCreateNotes => 'Hinweise für die Pflegekraft (optional)';

  @override
  String get bookingCreateSubmit => 'Buchungsanfrage senden';

  @override
  String get bookingCreateNoServices =>
      'Dieser Anbieter hat derzeit keine buchbaren Leistungen';

  @override
  String get bookingCreated =>
      'Buchungsanfrage gesendet, wartet auf Bestätigung';

  @override
  String get bookingDetailsTitle => 'Buchungsdetails';

  @override
  String get bookingNumberLabel => 'Buchungsnummer';

  @override
  String get bookingProviderLabel => 'Anbieter';

  @override
  String get bookingPriceLabel => 'Preis';

  @override
  String get bookingNursePhone => 'Telefon der Pflegekraft';

  @override
  String get bookingNursePhoneLocked =>
      'Sichtbar, sobald die Buchung angenommen ist';

  @override
  String get bookingNursePhoneHint =>
      'Die Nummer sieht der Patient nur nach Annahme und während des Besuchs.';

  @override
  String get reasonRated => 'Hat Bewertungen';

  @override
  String get reasonNearby => 'In deiner Nähe';

  @override
  String get reasonHasPrice => 'Hat einen Preis';

  @override
  String get commissionRulesTitle => 'Provisionsregeln';

  @override
  String get commissionRulesEmpty => 'Keine aktiven Provisionsregeln';

  @override
  String get commissionRulesEmptyHint =>
      'Ohne aktive Regel ist die Provision null. Füge eine Regel hinzu, um einen Satz festzulegen.';

  @override
  String get commissionAddRule => 'Regel hinzufügen';

  @override
  String get commissionCloseRule => 'Schließen';

  @override
  String get commissionScope => 'Geltungsbereich';

  @override
  String get commissionScopePlatform => 'Gesamte Plattform';

  @override
  String get commissionScopeKind => 'Anbietertyp';

  @override
  String get commissionScopeInstitution => 'Einrichtung';

  @override
  String get commissionScopeProvider => 'Sondervereinbarung';

  @override
  String get commissionProviderKind => 'Anbietertyp';

  @override
  String get commissionKindNurse => 'Pflegekraft';

  @override
  String get commissionKindInstitution => 'Einrichtung';

  @override
  String get commissionRatePercent => 'Satz %';

  @override
  String get commissionRateHint =>
      'Beispiel: 12,5 — wird so gespeichert, kein Standardwert';

  @override
  String get commissionFixedFee => 'Fixgebühr (Minor Units)';

  @override
  String get commissionLabel => 'Bezeichnung der Regel';

  @override
  String get commissionRateInvalid => 'Der Satz muss zwischen 0 und 100 liegen';

  @override
  String get commissionRuleSaved => 'Provisionsregel hinzugefügt';

  @override
  String get commissionRuleClosed => 'Regel geschlossen';

  @override
  String commissionRateValue(Object rate) {
    return 'Satz $rate%';
  }

  @override
  String get commissionAdminOnly =>
      'Provisionsregeln verwaltet nur der Plattform-Admin';

  @override
  String get directoryTitle => 'Einrichtungsverzeichnis';

  @override
  String get directorySearchHint => 'Nach Name oder Stadt suchen';

  @override
  String get directoryEmpty => 'Keine passenden freigegebenen Einrichtungen';

  @override
  String get directorySendRequest => 'Leistung anfragen';

  @override
  String get directoryRequestTitle => 'Serviceanfrage senden';

  @override
  String get directoryRequestNotes => 'Details der Anfrage';

  @override
  String get directoryRequestSent => 'Anfrage an die Einrichtung gesendet';

  @override
  String get directoryMyRequests => 'Meine Anfragen an Einrichtungen';

  @override
  String directoryCounts(Object nurses, Object services) {
    return '$nurses Pflegekräfte · $services Leistungen';
  }

  @override
  String get areaTitle => 'Mein Einsatzgebiet';

  @override
  String get areaGovernorate => 'Gouvernement';

  @override
  String get areaCity => 'Stadt oder Hauptviertel';

  @override
  String get areaNeighborhoods => 'Viertel, die du abdeckst';

  @override
  String get areaNeighborhoodsHint => 'Viertel mit Komma trennen';

  @override
  String get areaSaved => 'Einsatzgebiet gespeichert';

  @override
  String get areaRequired => 'Gouvernement und Stadt sind erforderlich';

  @override
  String get areaPrivacyNote =>
      'Dein Einsatzgebiet ist eine allgemeine Beschreibung für Patienten. Deine genaue Wohnadresse wird nie angezeigt, und dein aktueller Standort wird nur mit deiner Zustimmung geteilt.';

  @override
  String get areaShareLocation => 'Aktuellen Standort teilen';

  @override
  String get areaShareHint =>
      'Wird nur für eine ungefähre Entfernung genutzt, solange du verfügbar bist; jederzeit beendbar.';

  @override
  String get areaLocationShared => 'Standort geteilt';

  @override
  String get areaLocationStopped => 'Standortfreigabe beendet';

  @override
  String get areaLocationDenied => 'Standortzugriff wurde nicht erlaubt';

  @override
  String get areaLocationDisabled => 'Ortungsdienste sind am Gerät aus';

  @override
  String get areaLocationUnavailable =>
      'Standort konnte gerade nicht gelesen werden';

  @override
  String get adminCatalogTitle => 'Katalogverwaltung';

  @override
  String get adminAddCategory => 'Kategorie hinzufügen';

  @override
  String get adminAddService => 'Leistung hinzufügen';

  @override
  String get adminCategory => 'Kategorie';

  @override
  String get adminNameAr => 'Arabischer Name';

  @override
  String get adminNameEn => 'Englischer Name';

  @override
  String get adminDurationMinutes => 'Dauer in Minuten';

  @override
  String get adminRequiredFields =>
      'Arabischer und englischer Name sind erforderlich';

  @override
  String get adminCategorySaved => 'Kategorie hinzugefügt';

  @override
  String get adminServiceSaved => 'Leistung hinzugefügt';

  @override
  String get adminServiceUpdated => 'Status der Leistung aktualisiert';

  @override
  String get adminNeedCategoryFirst => 'Zuerst eine Kategorie hinzufügen';

  @override
  String get institutionServicesTitle => 'Leistungen der Einrichtung';

  @override
  String get institutionServicesEmpty => 'Noch keine Leistungen hinzugefügt';

  @override
  String get institutionAddService => 'Leistung hinzufügen';

  @override
  String get institutionServicesAllAdded =>
      'Alle Katalogleistungen sind bereits hinzugefügt';

  @override
  String get institutionServiceAdded => 'Leistung zur Einrichtung hinzugefügt';

  @override
  String get institutionServicePrice => 'Preis pro Besuch';

  @override
  String get institutionServiceSetPrice => 'Preis festlegen';

  @override
  String get institutionServiceNoPrice => 'Noch kein Preis';

  @override
  String get institutionServicePriceSaved => 'Preis gespeichert';

  @override
  String get institutionServicePriceInvalid => 'Ungültiger Preis';

  @override
  String get institutionDepartments => 'Abteilungen';

  @override
  String get institutionDepartmentsEmpty => 'Noch keine Abteilungen';

  @override
  String get institutionAddDepartment => 'Abteilung hinzufügen';

  @override
  String get institutionDepartmentName => 'Name der Abteilung';

  @override
  String get catalogFilterEligible => 'Leistungen, die ich anbieten kann';

  @override
  String get catalogEligible => 'Du kannst das anbieten';

  @override
  String get catalogNeedsCredential =>
      'Erfordert eine Qualifikation, die dir fehlt';

  @override
  String get catalogPendingApproval => 'Sichtbar nach Freigabe deines Kontos';

  @override
  String searchDistanceBand(Object band) {
    return 'Ungefähre Entfernung: $band km';
  }

  @override
  String get areaShareTracking =>
      'Tracking-Punkte während einer Buchung teilen';

  @override
  String get areaShareTrackingHint =>
      'Wenn aktiv, sieht der Patient deinen Standort nur während einer bestätigten Buchung. Punkte werden beim Ende der Buchung gelöscht.';

  @override
  String get areaTrackingOn => 'Tracking-Freigabe aktiviert';

  @override
  String get areaTrackingOff => 'Tracking-Freigabe deaktiviert';

  @override
  String get adminOverviewTitle => 'Admin-Panel';

  @override
  String get adminStatProviders => 'Anbieter';

  @override
  String get adminStatPendingVerification => 'Dokumente in Prüfung';

  @override
  String get adminStatBookings => 'Buchungen gesamt';

  @override
  String get adminStatGmv => 'Buchungswert';

  @override
  String get adminStatRevenue => 'Plattformumsatz';

  @override
  String get adminStatTickets => 'Offene Support-Tickets';

  @override
  String get adminPendingDocuments => 'Dokumente zur Prüfung';

  @override
  String get adminPendingDocumentsEmpty => 'Keine Dokumente zur Prüfung';

  @override
  String get adminApprove => 'Genehmigen';

  @override
  String get adminReject => 'Ablehnen';

  @override
  String get adminRejectReason => 'Ablehnungsgrund';

  @override
  String get adminApproveDone => 'Dokument genehmigt';

  @override
  String get adminRejectDone => 'Dokument abgelehnt';

  @override
  String get adminActionFailed => 'Aktion fehlgeschlagen';

  @override
  String get documentTypeNationalId => 'Personalausweis';

  @override
  String get documentTypeNursingLicense => 'Pflegelizenz';

  @override
  String get documentTypeMedicalReport => 'Medizinischer Bericht';

  @override
  String get documentTypePrescription => 'Rezept';

  @override
  String get documentTypeOther => 'Anderes Dokument';

  @override
  String get adminCurrencySuffix => 'EGP';

  @override
  String get adminProvidersTitle => 'Anbieter';

  @override
  String get adminProvidersEmpty => 'Keine Anbieter in diesem Status';

  @override
  String get adminProviderStatusApproved => 'Genehmigt';

  @override
  String get adminProviderStatusPending => 'In Prüfung';

  @override
  String get adminProviderStatusSuspended => 'Gesperrt';

  @override
  String get adminProviderStatusDraft => 'Entwurf';

  @override
  String get adminSuspend => 'Sperren';

  @override
  String get adminSuspendReason => 'Sperrgrund';

  @override
  String get adminProviderApproved => 'Anbieter genehmigt';

  @override
  String get adminProviderSuspended => 'Anbieter gesperrt';

  @override
  String get adminInstitutionsTitle => 'Einrichtungen';

  @override
  String get adminInstitutionsEmpty => 'Keine Einrichtungen in diesem Status';

  @override
  String get adminInstitutionStatusPending => 'In Prüfung';

  @override
  String get adminInstitutionStatusActive => 'Genehmigt';

  @override
  String get adminInstitutionStatusSuspended => 'Gesperrt';

  @override
  String get adminInstitutionStatusClosed => 'Geschlossen';

  @override
  String get adminInstitutionReason => 'Grund';

  @override
  String get adminInstitutionUpdated => 'Einrichtung aktualisiert';

  @override
  String get adminTicketsTitle => 'Support-Tickets';

  @override
  String get adminTicketsEmpty => 'Keine Tickets in diesem Status';

  @override
  String get adminTicketStatusOpen => 'Offen';

  @override
  String get adminTicketStatusInReview => 'In Bearbeitung';

  @override
  String get adminTicketStatusResolved => 'Gelöst';

  @override
  String get adminTicketStatusClosed => 'Geschlossen';

  @override
  String get adminReply => 'Antworten';

  @override
  String get adminInternalNote => 'Interne Notiz';

  @override
  String get adminReplySent => 'Antwort gesendet';

  @override
  String get adminCloseTicket => 'Ticket schließen';

  @override
  String get adminTicketClosed => 'Ticket geschlossen';

  @override
  String get adminBookingsTitle => 'Buchungen';

  @override
  String get adminBookingsAll => 'Alle';

  @override
  String get adminBookingsEmpty => 'Keine Buchungen in diesem Status';

  @override
  String get adminBookingStatusRequested => 'Angefragt';

  @override
  String get adminBookingStatusConfirmed => 'Bestätigt';

  @override
  String get adminBookingStatusInProgress => 'Läuft';

  @override
  String get adminBookingStatusCompleted => 'Abgeschlossen';

  @override
  String get adminBookingStatusCancelled => 'Storniert';

  @override
  String get adminBookingStatusDeclined => 'Abgelehnt';

  @override
  String get adminBookingStatusNoShow => 'Nicht erschienen';

  @override
  String get adminPaymentsTitle => 'Zahlungen und Provision';

  @override
  String get adminDailyRevenue => 'Umsatz, letzte 30 Tage';

  @override
  String get adminDailyRevenueEmpty =>
      'Keine Buchungen in den letzten 30 Tagen';

  @override
  String adminBookingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Buchungen',
      one: '1 Buchung',
    );
    return '$_temp0';
  }

  @override
  String get errorEmailInvalid => 'Diese E-Mail-Adresse ist ungültig';

  @override
  String get errorPhoneInvalid =>
      'Diese Telefonnummer ist ungültig. Bitte im internationalen Format, z. B. +201012345678';

  @override
  String get errorSignupDisabled =>
      'Die Registrierung ist derzeit serverseitig deaktiviert';

  @override
  String get errorServer => 'Der Server hat die Anfrage abgelehnt';

  @override
  String get welcomeTagline => 'Vertrauensvolle Pflege zu Hause';

  @override
  String get welcomePointVerified => 'Eine geprüfte Pflegekraft bei Ihnen';

  @override
  String get welcomePointFast => 'In einer Minute buchen';

  @override
  String get welcomePointTrack => 'Verfolgen Sie den Besuch';

  @override
  String get welcomeStart => 'Loslegen';

  @override
  String get welcomeHaveAccount => 'Ich habe schon ein Konto';

  @override
  String get welcomePointVerifiedDesc =>
      'Jede Pflegekraft wird vor dem ersten Besuch geprüft';

  @override
  String get welcomePointFastDesc =>
      'Leistung und Zeit wählen, in zwei Schritten bestätigen';

  @override
  String get welcomePointTrackDesc => 'Sehen Sie, wann die Pflegekraft kommt';

  @override
  String get authCallbackWorking => 'Wird abgeschlossen';

  @override
  String get authCallbackWorkingHint => 'Einen Moment, wir prüfen den Link';

  @override
  String get authCallbackConfirmed => 'Konto bestätigt';

  @override
  String get authCallbackConfirmedHint => 'Sie können sich jetzt anmelden';

  @override
  String get authCallbackNewPassword => 'Neues Passwort';

  @override
  String get authCallbackNewPasswordHint => 'Neues Passwort zweimal eingeben';

  @override
  String get authCallbackPasswordSaved => 'Passwort geändert';

  @override
  String get authCallbackPasswordSavedHint =>
      'Sie können sich mit dem neuen Passwort anmelden';

  @override
  String get authCallbackFailed => 'Dieser Link ist ungültig oder abgelaufen';

  @override
  String get authCallbackFailedHint => 'Fordern Sie einen neuen Link an';

  @override
  String get authCallbackBackToSignIn => 'Zurück zur Anmeldung';

  @override
  String get authCallbackGoHome => 'Weiter';

  @override
  String get authPasswordConfirmLabel => 'Passwort bestätigen';

  @override
  String get authPasswordSave => 'Passwort speichern';

  @override
  String get authPasswordMismatch => 'Die Passwörter stimmen nicht überein';
}
