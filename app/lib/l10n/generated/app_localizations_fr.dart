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
  String get authTagline => 'Des soins infirmiers de confiance à domicile';

  @override
  String get demoModeBanner => 'Version de démonstration — données fictives';

  @override
  String get authTermsNote =>
      'En continuant, tu acceptes les conditions d\'utilisation et la politique de confidentialité.';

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
  String get errorRateLimited =>
      'Trop de tentatives pour le moment, la demande n\'a pas abouti. Réessayez dans un instant.';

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
  String get navHome => 'Accueil';

  @override
  String get homeCtaTitle => 'Besoin d\'un infirmier maintenant ?';

  @override
  String get homeCtaSubtitle =>
      'Un infirmier vérifié vient chez toi, à l\'heure choisie, avec un prix clair avant la réservation.';

  @override
  String get homeCtaAction => 'Demander un infirmier';

  @override
  String get homeShortcutHomeNursing => 'Soins à domicile';

  @override
  String get homeShortcutInjections => 'Injections';

  @override
  String get homeShortcutInstitutions => 'Établissements';

  @override
  String get homeShortcutBookings => 'Mes réservations';

  @override
  String get homeNextVisitTitle => 'Ta prochaine visite';

  @override
  String get homeNextVisitEmpty =>
      'Aucune visite à venir. Réserve quand tu en as besoin.';

  @override
  String get homeTrackNote =>
      'Le suivi de la visite ne s’affiche que pendant une visite confirmée.';

  @override
  String get homeViewBooking => 'Détails de la réservation';

  @override
  String get homeHealthTipTitle => 'Conseil santé';

  @override
  String get homePopularServices => 'Services populaires';

  @override
  String get homeAvailableNurses => 'Infirmiers disponibles maintenant';

  @override
  String get homeAvailableNursesEmpty =>
      'Aucun infirmier disponible pour le moment. Réessaie la recherche plus tard.';

  @override
  String get homeRepeatBookings => 'Réserver à nouveau une visite passée';

  @override
  String get homeSeeAll => 'Tout voir';

  @override
  String homeFromPrice(Object price) {
    return 'à partir de $price';
  }

  @override
  String get homeTrustedInstitutions => 'Établissements vérifiés';

  @override
  String get homeInstitutionsEmpty =>
      'Pas encore d\'établissements vérifiés dans l\'annuaire.';

  @override
  String homeNursesCount(Object count) {
    return '$count infirmiers';
  }

  @override
  String get homeHealthFileReady => 'Ton dossier santé est prêt';

  @override
  String get homeHealthFileReadyHint =>
      'L\'infirmier ne voit les champs clés qu\'après avoir accepté la réservation.';

  @override
  String get homeHealthFileMissing => 'Complète ton dossier santé';

  @override
  String get homeHealthFileMissingHint =>
      'Le groupe sanguin et les allergies aident l\'infirmier à décider plus sûrement.';

  @override
  String get homeHealthTipBody =>
      'Bois assez d\'eau dans la journée, marche 30 minutes et mesure ta tension et ton sucre toujours à la même heure pour comparer correctement.';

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

  @override
  String get patientMedicalTitle => 'Mes informations de santé';

  @override
  String get medicalConsentTitle => 'Partage des informations médicales';

  @override
  String get medicalConsentBody =>
      'Sans votre accord, l\'infirmier ne voit que votre nom et votre rendez-vous.';

  @override
  String get medicalConsentSwitch =>
      'J\'accepte de partager mes informations médicales avec l\'infirmier traitant';

  @override
  String get medicalSectionTitle => 'Informations médicales';

  @override
  String get fieldDateOfBirth => 'Date de naissance';

  @override
  String get fieldGender => 'Sexe';

  @override
  String get genderFemale => 'Femme';

  @override
  String get genderMale => 'Homme';

  @override
  String get genderUnspecified => 'Non précisé';

  @override
  String get fieldBloodType => 'Groupe sanguin';

  @override
  String get fieldAllergies => 'Allergies';

  @override
  String get fieldChronic => 'Maladies chroniques';

  @override
  String get fieldMedications => 'Médicaments actuels';

  @override
  String get fieldMobility => 'Notes de mobilité';

  @override
  String get fieldNotesForProvider => 'Notes pour l\'infirmier';

  @override
  String get fieldEmergencyName => 'Nom du contact d\'urgence';

  @override
  String get fieldEmergencyPhone => 'Téléphone d\'urgence';

  @override
  String get addressesTitle => 'Adresses d\'intervention';

  @override
  String get addressEmpty => 'Aucune adresse pour le moment';

  @override
  String get addressAdd => 'Ajouter une adresse';

  @override
  String get addressLabel => 'Libellé de l\'adresse';

  @override
  String get addressLine => 'Adresse';

  @override
  String get addressCity => 'Ville';

  @override
  String get addressDistrict => 'Quartier';

  @override
  String get addressAccessNotes => 'Notes d\'accès';

  @override
  String get addressDefault => 'Définir comme adresse par défaut';

  @override
  String get addressDelete => 'Supprimer';

  @override
  String get bookingsTitle => 'Mes réservations';

  @override
  String get bookingsUpcoming => 'À venir';

  @override
  String get bookingsHistory => 'Historique';

  @override
  String get bookingsEmpty => 'Aucune réservation';

  @override
  String get bookingStatusRequested => 'En attente';

  @override
  String get bookingStatusConfirmed => 'Confirmée';

  @override
  String get bookingStatusInProgress => 'En cours';

  @override
  String get bookingStatusCompleted => 'Terminée';

  @override
  String get reviewsAction => 'Noter la visite';

  @override
  String get reviewsDialogTitle => 'Noter la visite';

  @override
  String get reviewsComment => 'Remarques (facultatif)';

  @override
  String get reviewsSaved => 'Avis envoyé, merci';

  @override
  String reviewsYourRating(Object rating) {
    return 'Note $rating sur 5';
  }

  @override
  String get bookingStatusCancelled => 'Annulée';

  @override
  String get bookingStatusDeclined => 'Refusée';

  @override
  String get bookingStatusNoShow => 'Absent';

  @override
  String get bookingTypeImmediate => 'Immédiat';

  @override
  String get bookingTypeScheduled => 'Planifié';

  @override
  String get bookingTypeShift => 'Vacation';

  @override
  String get bookingTypeRecurring => 'Récurrent';

  @override
  String get patientHomeRequestService => 'Demander des soins';

  @override
  String get patientHomeRequestServiceBody =>
      'Choisissez le service, l\'heure et le lieu dans le catalogue.';

  @override
  String get patientHomeHealthProfile => 'Mes informations de santé';

  @override
  String get nurseProfileTitle => 'Mon profil professionnel';

  @override
  String get nurseVerifiedBadge => 'Vérifié';

  @override
  String get nursePendingBadge => 'Vérification en cours';

  @override
  String get nurseStatYears => 'Années d\'expérience';

  @override
  String get nurseStatServices => 'Services';

  @override
  String get nurseStatCredentials => 'Diplômes';

  @override
  String get nurseNoProviderTitle => 'Pas encore de profil professionnel';

  @override
  String get nurseNoProviderBody =>
      'Ce compte n\'est pas lié à un prestataire infirmier. Contactez l\'administration.';

  @override
  String get verificationVerified => 'Vérifié';

  @override
  String get verificationPending => 'Vérification en cours';

  @override
  String get verificationHint =>
      'L\'administration vérifie vos diplômes et documents.';

  @override
  String get fieldYearsExperience => 'Années d\'expérience';

  @override
  String get fieldAbout => 'À propos de vous';

  @override
  String get fieldServiceRadius => 'Rayon d\'intervention (km)';

  @override
  String get fieldHomeVisits => 'Visites à domicile';

  @override
  String get fieldCenterVisits => 'Visites au centre';

  @override
  String get credentialsTitle => 'Diplômes et licences';

  @override
  String get credentialsAdd => 'Ajouter un diplôme';

  @override
  String get credentialsEmpty => 'Aucun diplôme ajouté';

  @override
  String get credentialTitle => 'Nom du diplôme';

  @override
  String get credentialIssuer => 'Délivré par';

  @override
  String get credentialReference => 'Numéro de référence';

  @override
  String get nurseServicesTitle => 'Mes services et tarifs';

  @override
  String get nurseServicesEmpty => 'Aucun service lié à votre compte';

  @override
  String get serviceApproved => 'Approuvé';

  @override
  String get servicePending => 'En attente d\'approbation';

  @override
  String get serviceRejected => 'Refusé';

  @override
  String get serviceSuspended => 'Suspendu';

  @override
  String get priceTitle => 'Tarif du service';

  @override
  String get priceAmount => 'Prix (EGP)';

  @override
  String get priceEdit => 'Modifier le tarif';

  @override
  String get priceNotSet => 'Aucun tarif défini';

  @override
  String get nurseEarningsTitle => 'Mes revenus';

  @override
  String get nurseEarningsBody =>
      'Votre montant net des services terminés, après commission.';

  @override
  String get nurseEarningsEmpty => 'Aucun service terminé';

  @override
  String get bookingAccept => 'Accepter';

  @override
  String get bookingDecline => 'Refuser';

  @override
  String get bookingStart => 'Démarrer le service';

  @override
  String get bookingComplete => 'Terminer le service';

  @override
  String get nurseAvatarChange => 'Changer la photo';

  @override
  String get nurseAvatarGallery => 'Depuis la galerie';

  @override
  String get nurseAvatarCamera => 'Depuis l\'appareil photo';

  @override
  String get nurseAvatarUpdated => 'Ta photo a été mise à jour';

  @override
  String get nurseAvatarUploadFailed =>
      'Impossible de téléverser la photo, réessaie';

  @override
  String get availabilityTitle => 'Horaires de travail';

  @override
  String get availabilityHint =>
      'Les moments où tu acceptes des réservations chaque semaine.';

  @override
  String get availabilityEmpty => 'Aucun horaire défini';

  @override
  String get availabilityAdd => 'Ajouter des horaires';

  @override
  String get availabilityDelete => 'Supprimer les horaires';

  @override
  String get availabilityWeekday => 'Jour';

  @override
  String get availabilitySaved => 'Horaires enregistrés';

  @override
  String get availabilityDeleted => 'Horaires supprimés';

  @override
  String get availabilityInvalidWindow =>
      'L\'heure de fin doit suivre l\'heure de début';

  @override
  String get fieldFrom => 'De';

  @override
  String get fieldTo => 'À';

  @override
  String get weekdaySunday => 'Dimanche';

  @override
  String get weekdayMonday => 'Lundi';

  @override
  String get weekdayTuesday => 'Mardi';

  @override
  String get weekdayWednesday => 'Mercredi';

  @override
  String get weekdayThursday => 'Jeudi';

  @override
  String get weekdayFriday => 'Vendredi';

  @override
  String get weekdaySaturday => 'Samedi';

  @override
  String get credentialDocument => 'Joindre une photo du document';

  @override
  String get credentialDocumentReady => 'Photo du document sélectionnée';

  @override
  String get credentialDocumentFailed => 'Impossible de joindre le document';

  @override
  String get institutionRegisterTitle => 'Enregistrer un établissement';

  @override
  String get institutionRegisterIntro =>
      'Remplis les informations de ton établissement. Il reste en attente jusqu\'à validation par un administrateur.';

  @override
  String get institutionName => 'Nom de l\'établissement';

  @override
  String get institutionType => 'Type';

  @override
  String get institutionTypeAgency => 'Agence de soins';

  @override
  String get institutionTypeHospital => 'Hôpital';

  @override
  String get institutionContactEmail => 'E-mail de contact';

  @override
  String get institutionContactPhone => 'Téléphone de contact';

  @override
  String get institutionCity => 'Ville';

  @override
  String get institutionAddress => 'Adresse';

  @override
  String get institutionRegistered =>
      'Inscription envoyée, en attente de validation';

  @override
  String get institutionEntryNone =>
      'Ton compte n\'est pas encore lié à un établissement';

  @override
  String get institutionProfileTitle => 'Profil de l\'établissement';

  @override
  String get institutionStatusPending =>
      'En attente de validation par l\'administration';

  @override
  String get institutionStatusActive => 'Validé';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get institutionBranches => 'Succursales';

  @override
  String get institutionBranchesEmpty => 'Aucune succursale';

  @override
  String get institutionAddBranch => 'Ajouter une succursale';

  @override
  String get institutionBranchName => 'Nom de la succursale';

  @override
  String get institutionTeam => 'Équipe';

  @override
  String get institutionTeamEmpty => 'Pas encore d\'autres membres';

  @override
  String get institutionAddStaff => 'Ajouter un membre';

  @override
  String get institutionStaffEmail => 'E-mail du membre';

  @override
  String get institutionStaffRole => 'Rôle';

  @override
  String get institutionStaffTitle => 'Fonction';

  @override
  String get institutionStaffAdded => 'Membre ajouté';

  @override
  String get institutionStaffRemoved => 'Membre supprimé';

  @override
  String get institutionStaffEmailUnknown =>
      'Aucun compte n\'est enregistré avec cet e-mail';

  @override
  String get institutionLastStaff =>
      'Impossible de supprimer le dernier membre';

  @override
  String get institutionRoleOwner => 'Propriétaire';

  @override
  String get institutionShifts => 'Gardes';

  @override
  String get institutionShiftsEmpty => 'Aucune garde';

  @override
  String get institutionAddShift => 'Ajouter une garde';

  @override
  String get institutionShiftStaff => 'Membre du personnel';

  @override
  String get institutionShiftStart => 'De';

  @override
  String get institutionShiftEnd => 'À';

  @override
  String get institutionCancelShift => 'Annuler la garde';

  @override
  String get institutionShiftCancelled => 'Annulée';

  @override
  String get institutionRequests => 'Demandes de service';

  @override
  String get institutionRequestsEmpty => 'Aucune demande de service';

  @override
  String get institutionAssignNurse => 'Assigner un infirmier';

  @override
  String get institutionNursesEmpty =>
      'Aucun infirmier assigné à cet établissement';

  @override
  String get institutionRequestAssigned => 'Demande assignée';

  @override
  String get institutionAssignBooking => 'Assigner la réservation';

  @override
  String get institutionAssignBookingIntro =>
      'Choisis qui, dans ton équipe, suit cette réservation. Les points de suivi et le dossier médical ne s\'ouvrent qu\'à la personne assignée.';

  @override
  String institutionAssignedTo(Object name) {
    return 'Assignée à $name';
  }

  @override
  String get institutionUnassigned => 'Non assignée';

  @override
  String get institutionAssignSaved => 'Affectation enregistrée';

  @override
  String get institutionSuggestNurse => 'Suggérer un infirmier';

  @override
  String get institutionSuggestEmpty =>
      'Aucun infirmier adapté à cette demande pour le moment';

  @override
  String get institutionRequestNew => 'Nouvelle';

  @override
  String get institutionRequestAssignedStatus => 'Assignée';

  @override
  String get institutionRequestScheduled => 'Planifiée';

  @override
  String get institutionRequestCompleted => 'Terminée';

  @override
  String get institutionRequestCancelled => 'Annulée';

  @override
  String get institutionBookings => 'Réservations de l\'établissement';

  @override
  String get institutionBookingsEmpty =>
      'Aucune réservation pour cet établissement';

  @override
  String get catalogTitle => 'Services';

  @override
  String get catalogSearchHint => 'Rechercher un service';

  @override
  String get catalogEmpty => 'Aucun service correspondant';

  @override
  String get catalogAllCategories => 'Tout';

  @override
  String get serviceDuration => 'Durée prévue';

  @override
  String serviceMinutes(Object count) {
    return '$count minutes';
  }

  @override
  String get serviceSupplies => 'Matériel fourni par le patient';

  @override
  String get serviceLocations => 'Lieu de la prestation';

  @override
  String get serviceRequiresDocument => 'Nécessite un document médical';

  @override
  String get serviceCredential => 'Qualification requise';

  @override
  String get serviceNoDescription => 'Aucune description pour ce service';

  @override
  String get locationHome => 'Domicile';

  @override
  String get locationCenter => 'Centre';

  @override
  String get locationHospital => 'Hôpital';

  @override
  String get searchTitle => 'Trouver un infirmier';

  @override
  String get searchFindNurse => 'Trouver un infirmier pour ce service';

  @override
  String get searchSortLabel => 'Trier';

  @override
  String get searchSortBest => 'Meilleure correspondance';

  @override
  String get searchSortPrice => 'Prix le plus bas';

  @override
  String get searchSortRating => 'Meilleure note';

  @override
  String get searchMinRating => 'Note minimale';

  @override
  String get searchRatingAny => 'Toute note';

  @override
  String get searchEmpty => 'Aucun infirmier ne correspond à ces filtres';

  @override
  String searchRatingValue(Object count, Object rating) {
    return 'Note $rating ($count avis)';
  }

  @override
  String get reasonVerified => 'Vérifié';

  @override
  String get reasonAvailability => 'A des horaires disponibles';

  @override
  String get searchBookAction => 'Réserver la visite';

  @override
  String searchResultsCount(Object count) {
    return '$count infirmiers disponibles';
  }

  @override
  String get searchViewProfile => 'Voir le profil complet';

  @override
  String get nursePublicTitle => 'Profil de l\'infirmier';

  @override
  String get nursePublicBook => 'Réserver une visite';

  @override
  String get nursePublicMissing => 'Ce prestataire n\'est pas disponible';

  @override
  String get nursePublicAbout => 'À propos';

  @override
  String get nursePublicCredentials => 'Certificats et formations';

  @override
  String get nursePublicServices => 'Services et tarifs';

  @override
  String get nursePublicArea => 'Zones d\'intervention';

  @override
  String get nursePublicAreaNote =>
      'Zones approximatives uniquement — pas d’adresse exacte ni de position en direct.';

  @override
  String get nursePublicReviews => 'Avis des patients';

  @override
  String get nursePublicYears => 'Années d\'expérience';

  @override
  String get nursePublicVisits => 'Visites terminées';

  @override
  String get nursePublicResponse => 'Réponse moyenne';

  @override
  String nursePublicMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String get nursePublicVerified => 'Vérifié';

  @override
  String get nursePublicPending => 'En attente';

  @override
  String get nursePublicAskPrice => 'Demander le prix';

  @override
  String get earningsTitle => 'Revenus';

  @override
  String get earningsTotal => 'Total net';

  @override
  String earningsCompletedCount(Object count) {
    return '$count visites terminées';
  }

  @override
  String get earningsEmpty => 'Aucune visite terminée pour l\'instant';

  @override
  String get bookingCreateTitle => 'Réserver une visite';

  @override
  String get bookingCreateService => 'Service';

  @override
  String get bookingCreateTime => 'Heure';

  @override
  String get bookingCreateSlotsHint =>
      'Créneaux de l\'infirmier — choisis-en un ou un autre horaire';

  @override
  String get bookingCreateAddress => 'Adresse';

  @override
  String get bookingCreateNotes => 'Remarques pour l\'infirmier (facultatif)';

  @override
  String get bookingCreateSubmit => 'Envoyer la demande';

  @override
  String get bookingCreateNoServices =>
      'Ce prestataire n\'a aucun service réservable pour le moment';

  @override
  String get bookingCreated => 'Demande envoyée, en attente de confirmation';

  @override
  String get bookingDetailsTitle => 'Détails de la réservation';

  @override
  String get bookingNumberLabel => 'Numéro de réservation';

  @override
  String get bookingProviderLabel => 'Prestataire';

  @override
  String get bookingPriceLabel => 'Prix';

  @override
  String get bookingNursePhone => 'Téléphone de l\'infirmier';

  @override
  String get bookingNursePhoneLocked =>
      'Affiché dès que la réservation est acceptée';

  @override
  String get bookingNursePhoneHint =>
      'Le numéro n\'est visible par le patient qu\'après acceptation et pendant la visite.';

  @override
  String get reasonRated => 'A des avis';

  @override
  String get reasonNearby => 'Près de chez toi';

  @override
  String get reasonHasPrice => 'A un prix';

  @override
  String get commissionRulesTitle => 'Règles de commission';

  @override
  String get commissionRulesEmpty => 'Aucune règle de commission active';

  @override
  String get commissionRulesEmptyHint =>
      'Sans règle active, la commission est nulle. Ajoute une règle pour fixer un taux.';

  @override
  String get commissionAddRule => 'Ajouter une règle';

  @override
  String get commissionCloseRule => 'Clôturer';

  @override
  String get commissionScope => 'Portée';

  @override
  String get commissionScopePlatform => 'Toute la plateforme';

  @override
  String get commissionScopeKind => 'Type de prestataire';

  @override
  String get commissionScopeInstitution => 'Établissement';

  @override
  String get commissionScopeProvider => 'Accord particulier';

  @override
  String get commissionProviderKind => 'Type de prestataire';

  @override
  String get commissionKindNurse => 'Infirmier';

  @override
  String get commissionKindInstitution => 'Établissement';

  @override
  String get commissionRatePercent => 'Taux %';

  @override
  String get commissionRateHint =>
      'Exemple : 12,5 — enregistré tel quel, aucun taux par défaut';

  @override
  String get commissionFixedFee => 'Frais fixes (unités mineures)';

  @override
  String get commissionLabel => 'Libellé de la règle';

  @override
  String get commissionRateInvalid => 'Le taux doit être entre 0 et 100';

  @override
  String get commissionRuleSaved => 'Règle de commission ajoutée';

  @override
  String get commissionRuleClosed => 'Règle clôturée';

  @override
  String commissionRateValue(Object rate) {
    return 'Taux $rate%';
  }

  @override
  String get commissionAdminOnly =>
      'Les règles de commission sont gérées par l\'admin de la plateforme';

  @override
  String get directoryTitle => 'Annuaire des établissements';

  @override
  String get directorySearchHint => 'Rechercher par nom ou par ville';

  @override
  String get directoryEmpty => 'Aucun établissement validé ne correspond';

  @override
  String get directorySendRequest => 'Demander un service';

  @override
  String get directoryRequestTitle => 'Envoyer une demande de service';

  @override
  String get directoryRequestNotes => 'Détails de la demande';

  @override
  String get directoryRequestSent => 'Demande envoyée à l\'établissement';

  @override
  String get directoryMyRequests => 'Mes demandes aux établissements';

  @override
  String directoryCounts(Object nurses, Object services) {
    return '$nurses infirmiers · $services services';
  }

  @override
  String get areaTitle => 'Ma zone d\'intervention';

  @override
  String get areaGovernorate => 'Gouvernorat';

  @override
  String get areaCity => 'Ville ou quartier principal';

  @override
  String get areaNeighborhoods => 'Quartiers couverts';

  @override
  String get areaNeighborhoodsHint => 'Sépare les quartiers par une virgule';

  @override
  String get areaSaved => 'Zone d\'intervention enregistrée';

  @override
  String get areaRequired => 'Le gouvernorat et la ville sont obligatoires';

  @override
  String get areaPrivacyNote =>
      'Ta zone d\'intervention est une description générale visible par les patients. Ton adresse exacte n\'est jamais affichée, et ta position actuelle n\'est partagée qu\'avec ton accord.';

  @override
  String get areaShareLocation => 'Partager ma position actuelle';

  @override
  String get areaShareHint =>
      'Utilisée uniquement pour estimer une distance approximative quand tu es disponible ; arrêtable à tout moment.';

  @override
  String get areaLocationShared => 'Position partagée';

  @override
  String get areaLocationStopped => 'Partage de position arrêté';

  @override
  String get areaLocationDenied => 'Accès à la position refusé';

  @override
  String get areaLocationDisabled =>
      'La localisation est désactivée sur cet appareil';

  @override
  String get areaLocationUnavailable =>
      'Impossible de lire la position maintenant';

  @override
  String get adminCatalogTitle => 'Gestion du catalogue';

  @override
  String get adminAddCategory => 'Ajouter une catégorie';

  @override
  String get adminAddService => 'Ajouter un service';

  @override
  String get adminCategory => 'Catégorie';

  @override
  String get adminNameAr => 'Nom arabe';

  @override
  String get adminNameEn => 'Nom anglais';

  @override
  String get adminDurationMinutes => 'Durée en minutes';

  @override
  String get adminRequiredFields =>
      'Les noms arabe et anglais sont obligatoires';

  @override
  String get adminCategorySaved => 'Catégorie ajoutée';

  @override
  String get adminServiceSaved => 'Service ajouté';

  @override
  String get adminServiceUpdated => 'Statut du service mis à jour';

  @override
  String get adminNeedCategoryFirst => 'Ajoute d\'abord une catégorie';

  @override
  String get institutionServicesTitle => 'Services de l\'établissement';

  @override
  String get institutionServicesEmpty => 'Aucun service ajouté';

  @override
  String get institutionAddService => 'Ajouter un service';

  @override
  String get institutionServicesAllAdded =>
      'Tous les services du catalogue sont déjà ajoutés';

  @override
  String get institutionServiceAdded => 'Service ajouté à l\'établissement';

  @override
  String get institutionServicePrice => 'Prix de la visite';

  @override
  String get institutionServiceSetPrice => 'Fixer le prix';

  @override
  String get institutionServiceNoPrice => 'Pas encore de prix';

  @override
  String get institutionServicePriceSaved => 'Prix enregistré';

  @override
  String get institutionServicePriceInvalid => 'Prix invalide';

  @override
  String get institutionDepartments => 'Départements';

  @override
  String get institutionDepartmentsEmpty => 'Aucun département';

  @override
  String get institutionAddDepartment => 'Ajouter un département';

  @override
  String get institutionDepartmentName => 'Nom du département';

  @override
  String get catalogFilterEligible => 'Services que je peux fournir';

  @override
  String get catalogEligible => 'Tu peux fournir ce service';

  @override
  String get catalogNeedsCredential =>
      'Nécessite une qualification que tu n\'as pas';

  @override
  String get catalogPendingApproval => 'Visible après validation de ton compte';

  @override
  String searchDistanceBand(Object band) {
    return 'Distance approximative : $band km';
  }

  @override
  String get areaShareTracking =>
      'Partager les points de suivi pendant une réservation';

  @override
  String get areaShareTrackingHint =>
      'Si activé, le patient voit ta position uniquement pendant une réservation confirmée. Les points sont supprimés dès la fin de la réservation.';

  @override
  String get areaTrackingOn => 'Partage du suivi activé';

  @override
  String get areaTrackingOff => 'Partage du suivi désactivé';

  @override
  String get adminOverviewTitle => 'Panneau d\'administration';

  @override
  String get adminStatProviders => 'Prestataires';

  @override
  String get adminStatPendingVerification => 'Documents en attente';

  @override
  String get adminStatBookings => 'Réservations totales';

  @override
  String get adminStatGmv => 'Valeur des réservations';

  @override
  String get adminStatRevenue => 'Revenus de la plateforme';

  @override
  String get adminStatTickets => 'Tickets ouverts';

  @override
  String get adminPendingDocuments => 'Documents à vérifier';

  @override
  String get adminPendingDocumentsEmpty => 'Aucun document à vérifier';

  @override
  String get adminApprove => 'Approuver';

  @override
  String get adminReject => 'Rejeter';

  @override
  String get adminRejectReason => 'Motif du refus';

  @override
  String get adminApproveDone => 'Document approuvé';

  @override
  String get adminRejectDone => 'Document refusé';

  @override
  String get adminActionFailed => 'Action impossible';

  @override
  String get documentTypeNationalId => 'Pièce d\'identité';

  @override
  String get documentTypeNursingLicense => 'Licence infirmière';

  @override
  String get documentTypeMedicalReport => 'Rapport médical';

  @override
  String get documentTypePrescription => 'Ordonnance';

  @override
  String get documentTypeOther => 'Autre document';

  @override
  String get adminCurrencySuffix => 'EGP';

  @override
  String get adminProvidersTitle => 'Prestataires';

  @override
  String get adminProvidersEmpty => 'Aucun prestataire dans cet état';

  @override
  String get adminProviderStatusApproved => 'Approuvé';

  @override
  String get adminProviderStatusPending => 'En attente';

  @override
  String get adminProviderStatusSuspended => 'Suspendu';

  @override
  String get adminProviderStatusDraft => 'Brouillon';

  @override
  String get adminSuspend => 'Suspendre';

  @override
  String get adminSuspendReason => 'Motif de la suspension';

  @override
  String get adminProviderApproved => 'Prestataire approuvé';

  @override
  String get adminProviderSuspended => 'Prestataire suspendu';

  @override
  String get adminInstitutionsTitle => 'Établissements';

  @override
  String get adminInstitutionsEmpty => 'Aucun établissement dans cet état';

  @override
  String get adminInstitutionStatusPending => 'En attente';

  @override
  String get adminInstitutionStatusActive => 'Approuvé';

  @override
  String get adminInstitutionStatusSuspended => 'Suspendu';

  @override
  String get adminInstitutionStatusClosed => 'Fermé';

  @override
  String get adminInstitutionReason => 'Motif';

  @override
  String get adminInstitutionUpdated => 'Établissement mis à jour';

  @override
  String get adminTicketsTitle => 'Tickets de support';

  @override
  String get adminTicketsEmpty => 'Aucun ticket dans cet état';

  @override
  String get adminTicketStatusOpen => 'Ouvert';

  @override
  String get adminTicketStatusInReview => 'En cours';

  @override
  String get adminTicketStatusResolved => 'Résolu';

  @override
  String get adminTicketStatusClosed => 'Fermé';

  @override
  String get adminReply => 'Répondre';

  @override
  String get adminInternalNote => 'Note interne';

  @override
  String get adminReplySent => 'Réponse envoyée';

  @override
  String get adminCloseTicket => 'Fermer le ticket';

  @override
  String get adminTicketClosed => 'Ticket fermé';

  @override
  String get adminBookingsTitle => 'Réservations';

  @override
  String get adminBookingsAll => 'Toutes';

  @override
  String get adminBookingsEmpty => 'Aucune réservation dans cet état';

  @override
  String get adminBookingStatusRequested => 'Demandée';

  @override
  String get adminBookingStatusConfirmed => 'Confirmée';

  @override
  String get adminBookingStatusInProgress => 'En cours';

  @override
  String get adminBookingStatusCompleted => 'Terminée';

  @override
  String get adminBookingStatusCancelled => 'Annulée';

  @override
  String get adminBookingStatusDeclined => 'Refusée';

  @override
  String get adminBookingStatusNoShow => 'Absent';

  @override
  String get adminPaymentsTitle => 'Paiements et commission';

  @override
  String get adminDailyRevenue => 'Revenus, 30 derniers jours';

  @override
  String get adminDailyRevenueEmpty =>
      'Aucune réservation ces 30 derniers jours';

  @override
  String adminBookingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réservations',
      one: '1 réservation',
    );
    return '$_temp0';
  }

  @override
  String get errorEmailInvalid => 'Cette adresse e-mail n\'est pas valide';

  @override
  String get errorPhoneInvalid =>
      'Ce numéro n\'est pas valide. Utilisez le format international, p. ex. +201012345678';

  @override
  String get errorSignupDisabled =>
      'L\'inscription est désactivée sur le serveur';

  @override
  String get errorServer => 'Le serveur a refusé la demande';

  @override
  String get welcomeTagline => 'Des soins infirmiers de confiance à domicile';

  @override
  String get welcomePointVerified => 'Une infirmière vérifiée chez vous';

  @override
  String get welcomePointFast => 'Réservez en une minute';

  @override
  String get welcomePointTrack => 'Suivez la visite en temps réel';

  @override
  String get welcomeStart => 'Commençons';

  @override
  String get welcomeHaveAccount => 'J\'ai déjà un compte';

  @override
  String get welcomePointVerifiedDesc =>
      'Chaque infirmière est vérifiée avant la première visite';

  @override
  String get welcomePointFastDesc =>
      'Choisissez le service et l\'heure, confirmez en deux étapes';

  @override
  String get welcomePointTrackDesc =>
      'Voyez quand l\'infirmière arrive et suivez la visite';

  @override
  String get authCallbackWorking => 'Finalisation';

  @override
  String get authCallbackWorkingHint => 'Un instant, nous vérifions le lien';

  @override
  String get authCallbackConfirmed => 'Votre compte est confirmé';

  @override
  String get authCallbackConfirmedHint =>
      'Vous pouvez vous connecter et réserver';

  @override
  String get authCallbackNewPassword => 'Nouveau mot de passe';

  @override
  String get authCallbackNewPasswordHint =>
      'Saisissez le nouveau mot de passe deux fois';

  @override
  String get authCallbackPasswordSaved => 'Mot de passe modifié';

  @override
  String get authCallbackPasswordSavedHint =>
      'Connectez-vous avec le nouveau mot de passe';

  @override
  String get authCallbackFailed => 'Ce lien est invalide ou expiré';

  @override
  String get authCallbackFailedHint =>
      'Demandez un nouveau lien depuis la connexion';

  @override
  String get authCallbackBackToSignIn => 'Retour à la connexion';

  @override
  String get authCallbackGoHome => 'Continuer';

  @override
  String get authPasswordConfirmLabel => 'Confirmer le mot de passe';

  @override
  String get authPasswordSave => 'Enregistrer';

  @override
  String get authPasswordMismatch => 'Les mots de passe ne correspondent pas';
}
