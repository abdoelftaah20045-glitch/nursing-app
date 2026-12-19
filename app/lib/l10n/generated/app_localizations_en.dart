// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Nursing services';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonBack => 'Back';

  @override
  String get commonEmpty => 'Nothing here yet';

  @override
  String get commonOffline => 'No internet connection';

  @override
  String get commonOfflineAction => 'Check your connection and try again';

  @override
  String get authSignInTitle => 'Sign in';

  @override
  String get authTagline => 'Trusted nursing care at home';

  @override
  String get demoModeBanner => 'Demo build — sample data only';

  @override
  String get authTermsNote =>
      'By continuing you agree to the terms of use and privacy policy.';

  @override
  String get authSignInSubtitle => 'With your email and password';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authSignInAction => 'Sign in';

  @override
  String get authSignUpLink => 'Create a new account';

  @override
  String get authForgotPasswordLink => 'Forgot your password?';

  @override
  String get authSignUpTitle => 'New account';

  @override
  String get authSignUpSubtitle =>
      'Enter your details and choose an account type';

  @override
  String get authFullNameLabel => 'Full name';

  @override
  String get authPhoneLabel => 'Phone number';

  @override
  String get authPhoneHint => 'Example: +201234567890';

  @override
  String get authPhoneOptional =>
      'Optional. Used for contact only, not for signing in';

  @override
  String get authAccountTypeLabel => 'Account type';

  @override
  String get authAccountTypePatient => 'Patient or care requester';

  @override
  String get authAccountTypeNurse => 'Nurse';

  @override
  String get authSignUpAction => 'Create account';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authResetTitle => 'Reset your password';

  @override
  String get authResetSubtitle => 'We will send a reset link to your email';

  @override
  String get authResetAction => 'Send the link';

  @override
  String get authResetSent =>
      'If the email is registered, a reset link will arrive within minutes';

  @override
  String get authConfirmEmailTitle => 'Confirm your email';

  @override
  String get authConfirmEmailBody =>
      'We sent a confirmation email. Open the link, then sign in.';

  @override
  String get authPasswordMinHint => 'At least 8 characters';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationInvalidEmail => 'Enter a valid email address';

  @override
  String get validationPasswordTooShort => 'Password is too short';

  @override
  String get validationInvalidPhone =>
      'Enter an international number starting with + and the country code';

  @override
  String get errorInvalidCredentials => 'Wrong email or password';

  @override
  String get errorEmailNotConfirmed =>
      'Email not confirmed. Open the confirmation link first.';

  @override
  String get errorEmailInUse => 'This email is already registered';

  @override
  String get errorWeakPassword => 'Weak password. Use at least 8 characters.';

  @override
  String get errorRateLimited =>
      'Too many attempts right now, so the request didn\'t go through. Try again shortly.';

  @override
  String get errorNetwork =>
      'Could not reach the server. Check your connection.';

  @override
  String get errorUnexpected => 'Something went wrong';

  @override
  String get errorNoRole => 'No role is linked to your account yet';

  @override
  String get errorUnsupportedRole =>
      'This role is not supported in this app version';

  @override
  String get errorConfigMissing =>
      'The server configuration is missing in this build';

  @override
  String get rolePatient => 'Patient';

  @override
  String get roleNurse => 'Nurse';

  @override
  String get roleAgencyStaff => 'Nursing agency staff';

  @override
  String get roleHospitalStaff => 'Hospital staff';

  @override
  String get roleSuperAdmin => 'Platform administrator';

  @override
  String get homeTitlePatient => 'Find a nurse';

  @override
  String get homeTitleNurse => 'My requests';

  @override
  String get homeTitleAgency => 'Agency dashboard';

  @override
  String get homeTitleHospital => 'Hospital dashboard';

  @override
  String get homeTitleAdmin => 'Platform administration';

  @override
  String homeWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get homePlaceholderNotice =>
      'This screen is the foundation for the next phase: booking and services build on it.';

  @override
  String get homeEmptyBookings => 'No bookings yet';

  @override
  String get navHome => 'Home';

  @override
  String get homeCtaTitle => 'Need a nurse now?';

  @override
  String get homeCtaSubtitle =>
      'A verified nurse comes to you, at a time you pick, with a clear price before you book.';

  @override
  String get homeCtaAction => 'Request a nurse';

  @override
  String get homeShortcutHomeNursing => 'Home nursing';

  @override
  String get homeShortcutInjections => 'Injections';

  @override
  String get homeShortcutInstitutions => 'Institutions';

  @override
  String get homeShortcutBookings => 'My bookings';

  @override
  String get homeNextVisitTitle => 'Your next visit';

  @override
  String get homeNextVisitEmpty => 'No upcoming visit. Book when you need one.';

  @override
  String get homeTrackNote =>
      'Visit tracking shows during a confirmed visit only.';

  @override
  String get homeViewBooking => 'Booking details';

  @override
  String get homeHealthTipTitle => 'Health tip';

  @override
  String get homePopularServices => 'Popular services';

  @override
  String get homeAvailableNurses => 'Nurses available now';

  @override
  String get homeAvailableNursesEmpty =>
      'No nurse is open for booking right now. Try the search in a bit.';

  @override
  String get homeRepeatBookings => 'Book a past visit again';

  @override
  String get homeSeeAll => 'See all';

  @override
  String homeFromPrice(Object price) {
    return 'From $price';
  }

  @override
  String get homeTrustedInstitutions => 'Verified institutions';

  @override
  String get homeInstitutionsEmpty =>
      'No verified institutions in the directory yet.';

  @override
  String homeNursesCount(Object count) {
    return '$count nurses';
  }

  @override
  String get homeHealthFileReady => 'Your health file is ready';

  @override
  String get homeHealthFileReadyHint =>
      'The treating nurse sees the key fields only after accepting the booking.';

  @override
  String get homeHealthFileMissing => 'Complete your health file';

  @override
  String get homeHealthFileMissingHint =>
      'Blood type and allergies help the nurse make a safer decision.';

  @override
  String get homeHealthTipBody =>
      'Drink enough water through the day, walk 30 minutes, and measure your blood pressure and sugar at the same time each time so the numbers are comparable.';

  @override
  String get profileTitle => 'My account';

  @override
  String get profileFullName => 'Full name';

  @override
  String get profilePhone => 'Phone number';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileRole => 'Role';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileTheme => 'Appearance';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileSaved => 'Saved';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get splashLoading => 'Checking your account…';

  @override
  String get unsupportedTitle => 'Account not ready';

  @override
  String get unsupportedBody =>
      'Contact the platform administration to activate your role.';

  @override
  String get onboardingTitle => 'Complete your profile';

  @override
  String get onboardingSubtitle =>
      'We need these details so we know who to contact and where to send the nurse.';

  @override
  String get onboardingNurseNote =>
      'Your professional details (license, credentials, documents) come next inside your account.';

  @override
  String get onboardingAction => 'Save and continue';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccount => 'Account details';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsHelp => 'Help and support';

  @override
  String get settingsVersion => 'Version';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsUnread => 'Unread';

  @override
  String get supportTitle => 'Help and support';

  @override
  String get supportIntro =>
      'Describe your issue and we will receive it. Do not include sensitive medical details here.';

  @override
  String get supportSubject => 'Subject';

  @override
  String get supportDescription => 'Details';

  @override
  String get supportCategory => 'Type';

  @override
  String get supportSubmit => 'Send';

  @override
  String get supportSent => 'We received your request. We will contact you.';

  @override
  String get categoryServiceQuality => 'Service quality';

  @override
  String get categorySafety => 'Safety';

  @override
  String get categoryBilling => 'Billing';

  @override
  String get categoryConduct => 'Conduct';

  @override
  String get categoryTechnical => 'Technical issue';

  @override
  String get categoryOther => 'Other';

  @override
  String get accountBlockedTitle => 'Account suspended';

  @override
  String get accountBlockedBody =>
      'Contact the platform administration to learn why.';

  @override
  String get notificationBookingRequested => 'New booking request';

  @override
  String get notificationBookingConfirmed => 'Booking confirmed';

  @override
  String get notificationBookingCancelled => 'Booking cancelled';

  @override
  String get notificationBookingCompleted => 'Service completed';

  @override
  String get notificationAccountVerified => 'Your account is verified';

  @override
  String get patientMedicalTitle => 'My health details';

  @override
  String get medicalConsentTitle => 'Sharing medical information';

  @override
  String get medicalConsentBody =>
      'Without your consent, the nurse sees only your name and appointment.';

  @override
  String get medicalConsentSwitch =>
      'I agree to share my medical details with the treating nurse';

  @override
  String get medicalSectionTitle => 'Medical information';

  @override
  String get fieldDateOfBirth => 'Date of birth';

  @override
  String get fieldGender => 'Gender';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get genderUnspecified => 'Not specified';

  @override
  String get fieldBloodType => 'Blood type';

  @override
  String get fieldAllergies => 'Allergies';

  @override
  String get fieldChronic => 'Chronic conditions';

  @override
  String get fieldMedications => 'Current medications';

  @override
  String get fieldMobility => 'Mobility notes';

  @override
  String get fieldNotesForProvider => 'Notes for the nurse';

  @override
  String get fieldEmergencyName => 'Emergency contact name';

  @override
  String get fieldEmergencyPhone => 'Emergency phone';

  @override
  String get addressesTitle => 'Service addresses';

  @override
  String get addressEmpty => 'No addresses yet';

  @override
  String get addressAdd => 'Add address';

  @override
  String get addressLabel => 'Address label';

  @override
  String get addressLine => 'Address';

  @override
  String get addressCity => 'City';

  @override
  String get addressDistrict => 'District';

  @override
  String get addressAccessNotes => 'Access notes';

  @override
  String get addressDefault => 'Make it the default address';

  @override
  String get addressDelete => 'Delete';

  @override
  String get bookingsTitle => 'My bookings';

  @override
  String get bookingsUpcoming => 'Upcoming';

  @override
  String get bookingsHistory => 'History';

  @override
  String get bookingsEmpty => 'No bookings';

  @override
  String get bookingStatusRequested => 'Awaiting approval';

  @override
  String get bookingStatusConfirmed => 'Confirmed';

  @override
  String get bookingStatusInProgress => 'In progress';

  @override
  String get bookingStatusCompleted => 'Completed';

  @override
  String get reviewsAction => 'Rate the visit';

  @override
  String get reviewsDialogTitle => 'Rate the visit';

  @override
  String get reviewsComment => 'Notes (optional)';

  @override
  String get reviewsSaved => 'Review sent, thank you';

  @override
  String reviewsYourRating(Object rating) {
    return 'Rating $rating of 5';
  }

  @override
  String get bookingStatusCancelled => 'Cancelled';

  @override
  String get bookingStatusDeclined => 'Declined';

  @override
  String get bookingStatusNoShow => 'No show';

  @override
  String get bookingTypeImmediate => 'Immediate';

  @override
  String get bookingTypeScheduled => 'Scheduled';

  @override
  String get bookingTypeShift => 'Shift';

  @override
  String get bookingTypeRecurring => 'Recurring';

  @override
  String get patientHomeRequestService => 'Request nursing care';

  @override
  String get patientHomeRequestServiceBody =>
      'Choose the service, time and place from the catalog.';

  @override
  String get patientHomeHealthProfile => 'My health details';

  @override
  String get nurseProfileTitle => 'My professional profile';

  @override
  String get nurseVerifiedBadge => 'Verified';

  @override
  String get nursePendingBadge => 'Verification pending';

  @override
  String get nurseStatYears => 'Years of experience';

  @override
  String get nurseStatServices => 'Services';

  @override
  String get nurseStatCredentials => 'Credentials';

  @override
  String get nurseNoProviderTitle => 'No professional profile yet';

  @override
  String get nurseNoProviderBody =>
      'This account is not linked to a nurse provider. Contact the administration.';

  @override
  String get verificationVerified => 'Verified';

  @override
  String get verificationPending => 'Verification pending';

  @override
  String get verificationHint =>
      'The administration reviews your credentials and documents.';

  @override
  String get fieldYearsExperience => 'Years of experience';

  @override
  String get fieldAbout => 'About you';

  @override
  String get fieldServiceRadius => 'Service radius (km)';

  @override
  String get fieldHomeVisits => 'Home visits';

  @override
  String get fieldCenterVisits => 'Center visits';

  @override
  String get credentialsTitle => 'Credentials and licenses';

  @override
  String get credentialsAdd => 'Add credential';

  @override
  String get credentialsEmpty => 'No credentials added yet';

  @override
  String get credentialTitle => 'Credential name';

  @override
  String get credentialIssuer => 'Issued by';

  @override
  String get credentialReference => 'Reference number';

  @override
  String get nurseServicesTitle => 'My services and prices';

  @override
  String get nurseServicesEmpty => 'No services linked to your account yet';

  @override
  String get serviceApproved => 'Approved';

  @override
  String get servicePending => 'Awaiting approval';

  @override
  String get serviceRejected => 'Rejected';

  @override
  String get serviceSuspended => 'Suspended';

  @override
  String get priceTitle => 'Service price';

  @override
  String get priceAmount => 'Price (EGP)';

  @override
  String get priceEdit => 'Edit price';

  @override
  String get priceNotSet => 'No price set yet';

  @override
  String get nurseEarningsTitle => 'My earnings';

  @override
  String get nurseEarningsBody =>
      'Your net amount from completed services, after commission.';

  @override
  String get nurseEarningsEmpty => 'No completed services yet';

  @override
  String get bookingAccept => 'Accept';

  @override
  String get bookingDecline => 'Decline';

  @override
  String get bookingStart => 'Start service';

  @override
  String get bookingComplete => 'Complete service';

  @override
  String get nurseAvatarChange => 'Change photo';

  @override
  String get nurseAvatarGallery => 'From gallery';

  @override
  String get nurseAvatarCamera => 'From camera';

  @override
  String get nurseAvatarUpdated => 'Your photo was updated';

  @override
  String get nurseAvatarUploadFailed => 'Could not upload the photo, try again';

  @override
  String get availabilityTitle => 'Working hours';

  @override
  String get availabilityHint => 'The times you accept bookings each week.';

  @override
  String get availabilityEmpty => 'No working hours set yet';

  @override
  String get availabilityAdd => 'Add hours';

  @override
  String get availabilityDelete => 'Delete hours';

  @override
  String get availabilityWeekday => 'Day';

  @override
  String get availabilitySaved => 'Working hours saved';

  @override
  String get availabilityDeleted => 'Working hours deleted';

  @override
  String get availabilityInvalidWindow => 'End time must be after start time';

  @override
  String get fieldFrom => 'From';

  @override
  String get fieldTo => 'To';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get credentialDocument => 'Attach document photo';

  @override
  String get credentialDocumentReady => 'Document photo selected';

  @override
  String get credentialDocumentFailed => 'Could not attach the document';

  @override
  String get institutionRegisterTitle => 'Register an institution';

  @override
  String get institutionRegisterIntro =>
      'Fill in your institution details. It stays pending until an admin approves it.';

  @override
  String get institutionName => 'Institution name';

  @override
  String get institutionType => 'Type';

  @override
  String get institutionTypeAgency => 'Nursing agency';

  @override
  String get institutionTypeHospital => 'Hospital';

  @override
  String get institutionContactEmail => 'Contact email';

  @override
  String get institutionContactPhone => 'Contact phone';

  @override
  String get institutionCity => 'City';

  @override
  String get institutionAddress => 'Address';

  @override
  String get institutionRegistered => 'Registration sent, waiting for approval';

  @override
  String get institutionEntryNone =>
      'Your account is not linked to an institution yet';

  @override
  String get institutionProfileTitle => 'Institution profile';

  @override
  String get institutionStatusPending => 'Waiting for admin approval';

  @override
  String get institutionStatusActive => 'Approved';

  @override
  String get commonDelete => 'Delete';

  @override
  String get institutionBranches => 'Branches';

  @override
  String get institutionBranchesEmpty => 'No branches yet';

  @override
  String get institutionAddBranch => 'Add branch';

  @override
  String get institutionBranchName => 'Branch name';

  @override
  String get institutionTeam => 'Team';

  @override
  String get institutionTeamEmpty => 'No other staff yet';

  @override
  String get institutionAddStaff => 'Add staff';

  @override
  String get institutionStaffEmail => 'Staff email';

  @override
  String get institutionStaffRole => 'Role';

  @override
  String get institutionStaffTitle => 'Job title';

  @override
  String get institutionStaffAdded => 'Staff member added';

  @override
  String get institutionStaffRemoved => 'Staff member removed';

  @override
  String get institutionStaffEmailUnknown =>
      'No account is registered with this email';

  @override
  String get institutionLastStaff => 'You cannot remove the last staff member';

  @override
  String get institutionRoleOwner => 'Owner';

  @override
  String get institutionShifts => 'Shifts';

  @override
  String get institutionShiftsEmpty => 'No shifts yet';

  @override
  String get institutionAddShift => 'Add shift';

  @override
  String get institutionShiftStaff => 'Staff member';

  @override
  String get institutionShiftStart => 'From';

  @override
  String get institutionShiftEnd => 'To';

  @override
  String get institutionCancelShift => 'Cancel shift';

  @override
  String get institutionShiftCancelled => 'Cancelled';

  @override
  String get institutionRequests => 'Service requests';

  @override
  String get institutionRequestsEmpty => 'No service requests';

  @override
  String get institutionAssignNurse => 'Assign a nurse';

  @override
  String get institutionNursesEmpty => 'No nurses assigned to this institution';

  @override
  String get institutionRequestAssigned => 'Request assigned';

  @override
  String get institutionAssignBooking => 'Assign booking';

  @override
  String get institutionAssignBookingIntro =>
      'Pick who from your team follows this booking. Tracking points and the medical file open only to the assigned staff member.';

  @override
  String institutionAssignedTo(Object name) {
    return 'Assigned to $name';
  }

  @override
  String get institutionUnassigned => 'Unassigned';

  @override
  String get institutionAssignSaved => 'Assignment saved';

  @override
  String get institutionSuggestNurse => 'Suggest a nurse';

  @override
  String get institutionSuggestEmpty =>
      'No suitable nurse for this request right now';

  @override
  String get institutionRequestNew => 'New';

  @override
  String get institutionRequestAssignedStatus => 'Assigned';

  @override
  String get institutionRequestScheduled => 'Scheduled';

  @override
  String get institutionRequestCompleted => 'Completed';

  @override
  String get institutionRequestCancelled => 'Cancelled';

  @override
  String get institutionBookings => 'Institution bookings';

  @override
  String get institutionBookingsEmpty => 'No bookings for this institution';

  @override
  String get catalogTitle => 'Services';

  @override
  String get catalogSearchHint => 'Search for a service';

  @override
  String get catalogEmpty => 'No matching services';

  @override
  String get catalogAllCategories => 'All';

  @override
  String get serviceDuration => 'Expected duration';

  @override
  String serviceMinutes(Object count) {
    return '$count minutes';
  }

  @override
  String get serviceSupplies => 'Supplies the patient provides';

  @override
  String get serviceLocations => 'Where the service is provided';

  @override
  String get serviceRequiresDocument => 'Requires a medical document';

  @override
  String get serviceCredential => 'Required credential';

  @override
  String get serviceNoDescription => 'No description for this service';

  @override
  String get locationHome => 'Home';

  @override
  String get locationCenter => 'Center';

  @override
  String get locationHospital => 'Hospital';

  @override
  String get searchTitle => 'Find a nurse';

  @override
  String get searchFindNurse => 'Find a nurse for this service';

  @override
  String get searchSortLabel => 'Sort';

  @override
  String get searchSortBest => 'Best match';

  @override
  String get searchSortPrice => 'Lowest price';

  @override
  String get searchSortRating => 'Highest rating';

  @override
  String get searchMinRating => 'Minimum rating';

  @override
  String get searchRatingAny => 'Any rating';

  @override
  String get searchEmpty => 'No nurse matches these filters';

  @override
  String searchRatingValue(Object count, Object rating) {
    return 'Rating $rating ($count reviews)';
  }

  @override
  String get reasonVerified => 'Verified';

  @override
  String get reasonAvailability => 'Has available hours';

  @override
  String get searchBookAction => 'Book the visit';

  @override
  String searchResultsCount(Object count) {
    return '$count nurses available';
  }

  @override
  String get searchViewProfile => 'View full profile';

  @override
  String get nursePublicTitle => 'Nurse profile';

  @override
  String get nursePublicBook => 'Book a visit';

  @override
  String get nursePublicMissing => 'This provider is not available';

  @override
  String get nursePublicAbout => 'About';

  @override
  String get nursePublicCredentials => 'Certificates and courses';

  @override
  String get nursePublicServices => 'Services and prices';

  @override
  String get nursePublicArea => 'Service areas';

  @override
  String get nursePublicAreaNote =>
      'Approximate areas only — no exact address or live location.';

  @override
  String get nursePublicReviews => 'Patient reviews';

  @override
  String get nursePublicYears => 'Years of experience';

  @override
  String get nursePublicVisits => 'Completed visits';

  @override
  String get nursePublicResponse => 'Avg. response';

  @override
  String nursePublicMinutes(Object minutes) {
    return '$minutes min';
  }

  @override
  String get nursePublicVerified => 'Verified';

  @override
  String get nursePublicPending => 'Pending';

  @override
  String get nursePublicAskPrice => 'Ask for price';

  @override
  String get earningsTitle => 'Earnings';

  @override
  String get earningsTotal => 'Total net earnings';

  @override
  String earningsCompletedCount(Object count) {
    return '$count completed visits';
  }

  @override
  String get earningsEmpty =>
      'No completed visits yet — the first one will show here';

  @override
  String get bookingCreateTitle => 'Book a visit';

  @override
  String get bookingCreateService => 'Service';

  @override
  String get bookingCreateTime => 'Time';

  @override
  String get bookingCreateSlotsHint =>
      'The nurse\'s open times — pick one or choose another time';

  @override
  String get bookingCreateAddress => 'Address';

  @override
  String get bookingCreateNotes => 'Notes for the nurse (optional)';

  @override
  String get bookingCreateSubmit => 'Send booking request';

  @override
  String get bookingCreateNoServices =>
      'This provider has no services open for booking right now';

  @override
  String get bookingCreated =>
      'Booking request sent, waiting for the nurse to accept';

  @override
  String get bookingDetailsTitle => 'Booking details';

  @override
  String get bookingNumberLabel => 'Booking number';

  @override
  String get bookingProviderLabel => 'Provider';

  @override
  String get bookingPriceLabel => 'Price';

  @override
  String get bookingNursePhone => 'Nurse phone';

  @override
  String get bookingNursePhoneLocked => 'Shown after the booking is accepted';

  @override
  String get bookingNursePhoneHint =>
      'The number is available to the patient only after acceptance and during the visit.';

  @override
  String get reasonRated => 'Has reviews';

  @override
  String get reasonNearby => 'Near you';

  @override
  String get reasonHasPrice => 'Has a price';

  @override
  String get commissionRulesTitle => 'Commission rules';

  @override
  String get commissionRulesEmpty => 'No active commission rules';

  @override
  String get commissionRulesEmptyHint =>
      'With no active rule the commission is zero. Add a rule to set a rate.';

  @override
  String get commissionAddRule => 'Add rule';

  @override
  String get commissionCloseRule => 'Close';

  @override
  String get commissionScope => 'Scope';

  @override
  String get commissionScopePlatform => 'Whole platform';

  @override
  String get commissionScopeKind => 'Provider type';

  @override
  String get commissionScopeInstitution => 'Institution';

  @override
  String get commissionScopeProvider => 'Special agreement';

  @override
  String get commissionProviderKind => 'Provider type';

  @override
  String get commissionKindNurse => 'Nurse';

  @override
  String get commissionKindInstitution => 'Institution';

  @override
  String get commissionRatePercent => 'Rate %';

  @override
  String get commissionRateHint =>
      'Example: 12.5 — stored as entered, no default rate';

  @override
  String get commissionFixedFee => 'Fixed fee (minor units)';

  @override
  String get commissionLabel => 'Rule label';

  @override
  String get commissionRateInvalid => 'The rate must be between 0 and 100';

  @override
  String get commissionRuleSaved => 'Commission rule added';

  @override
  String get commissionRuleClosed => 'Rule closed';

  @override
  String commissionRateValue(Object rate) {
    return 'Rate $rate%';
  }

  @override
  String get commissionAdminOnly =>
      'Commission rules are managed by the platform admin only';

  @override
  String get directoryTitle => 'Institution directory';

  @override
  String get directorySearchHint => 'Search by institution name or city';

  @override
  String get directoryEmpty => 'No approved institutions match';

  @override
  String get directorySendRequest => 'Request service';

  @override
  String get directoryRequestTitle => 'Send a service request';

  @override
  String get directoryRequestNotes => 'Request details';

  @override
  String get directoryRequestSent => 'Request sent to the institution';

  @override
  String get directoryMyRequests => 'My institution requests';

  @override
  String directoryCounts(Object nurses, Object services) {
    return '$nurses nurses · $services services';
  }

  @override
  String get areaTitle => 'My service area';

  @override
  String get areaGovernorate => 'Governorate';

  @override
  String get areaCity => 'City or main district';

  @override
  String get areaNeighborhoods => 'Neighborhoods you cover';

  @override
  String get areaNeighborhoodsHint => 'Separate neighborhoods with a comma';

  @override
  String get areaSaved => 'Service area saved';

  @override
  String get areaRequired => 'Governorate and city are required';

  @override
  String get areaPrivacyNote =>
      'Your service area is a general description shown to patients. Your exact home address is never shown, and your current location is shared only with your consent.';

  @override
  String get areaShareLocation => 'Share my current location';

  @override
  String get areaShareHint =>
      'Used only to estimate an approximate distance while you are available; you can stop it anytime.';

  @override
  String get areaLocationShared => 'Your location was shared';

  @override
  String get areaLocationStopped => 'Location sharing stopped';

  @override
  String get areaLocationDenied => 'Location access was not allowed';

  @override
  String get areaLocationDisabled => 'Location services are off on this device';

  @override
  String get areaLocationUnavailable => 'Could not read the location right now';

  @override
  String get adminCatalogTitle => 'Catalog management';

  @override
  String get adminAddCategory => 'Add category';

  @override
  String get adminAddService => 'Add service';

  @override
  String get adminCategory => 'Category';

  @override
  String get adminNameAr => 'Arabic name';

  @override
  String get adminNameEn => 'English name';

  @override
  String get adminDurationMinutes => 'Duration in minutes';

  @override
  String get adminRequiredFields => 'Arabic and English names are required';

  @override
  String get adminCategorySaved => 'Category added';

  @override
  String get adminServiceSaved => 'Service added';

  @override
  String get adminServiceUpdated => 'Service status updated';

  @override
  String get adminNeedCategoryFirst => 'Add a category first';

  @override
  String get institutionServicesTitle => 'Institution services';

  @override
  String get institutionServicesEmpty => 'No services added yet';

  @override
  String get institutionAddService => 'Add service';

  @override
  String get institutionServicesAllAdded =>
      'All catalog services are already added';

  @override
  String get institutionServiceAdded => 'Service added to the institution';

  @override
  String get institutionServicePrice => 'Visit price';

  @override
  String get institutionServiceSetPrice => 'Set price';

  @override
  String get institutionServiceNoPrice => 'No price yet';

  @override
  String get institutionServicePriceSaved => 'Price saved';

  @override
  String get institutionServicePriceInvalid => 'Invalid price';

  @override
  String get institutionDepartments => 'Departments';

  @override
  String get institutionDepartmentsEmpty => 'No departments yet';

  @override
  String get institutionAddDepartment => 'Add department';

  @override
  String get institutionDepartmentName => 'Department name';

  @override
  String get catalogFilterEligible => 'Services I can provide';

  @override
  String get catalogEligible => 'You can provide this';

  @override
  String get catalogNeedsCredential => 'Needs a credential you have not added';

  @override
  String get catalogPendingApproval => 'Visible after your account is approved';

  @override
  String searchDistanceBand(Object band) {
    return 'Approximate distance: $band km';
  }

  @override
  String get areaShareTracking => 'Share tracking points during a booking';

  @override
  String get areaShareTrackingHint =>
      'If on, the patient sees your location only during a confirmed booking. Points are deleted as soon as a booking ends.';

  @override
  String get areaTrackingOn => 'Tracking sharing turned on';

  @override
  String get areaTrackingOff => 'Tracking sharing turned off';

  @override
  String get adminOverviewTitle => 'Admin panel';

  @override
  String get adminStatProviders => 'Providers';

  @override
  String get adminStatPendingVerification => 'Documents awaiting review';

  @override
  String get adminStatBookings => 'Total bookings';

  @override
  String get adminStatGmv => 'Booking value';

  @override
  String get adminStatRevenue => 'Platform revenue';

  @override
  String get adminStatTickets => 'Open support tickets';

  @override
  String get adminPendingDocuments => 'Documents awaiting review';

  @override
  String get adminPendingDocumentsEmpty => 'No documents awaiting review';

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminReject => 'Reject';

  @override
  String get adminRejectReason => 'Reason for rejection';

  @override
  String get adminApproveDone => 'Document approved';

  @override
  String get adminRejectDone => 'Document rejected';

  @override
  String get adminActionFailed => 'The action could not be completed';

  @override
  String get documentTypeNationalId => 'National ID';

  @override
  String get documentTypeNursingLicense => 'Nursing license';

  @override
  String get documentTypeMedicalReport => 'Medical report';

  @override
  String get documentTypePrescription => 'Prescription';

  @override
  String get documentTypeOther => 'Other document';

  @override
  String get adminCurrencySuffix => 'EGP';

  @override
  String get adminProvidersTitle => 'Providers';

  @override
  String get adminProvidersEmpty => 'No providers in this state';

  @override
  String get adminProviderStatusApproved => 'Approved';

  @override
  String get adminProviderStatusPending => 'Awaiting review';

  @override
  String get adminProviderStatusSuspended => 'Suspended';

  @override
  String get adminProviderStatusDraft => 'Draft';

  @override
  String get adminSuspend => 'Suspend';

  @override
  String get adminSuspendReason => 'Reason for suspension';

  @override
  String get adminProviderApproved => 'Provider approved';

  @override
  String get adminProviderSuspended => 'Provider suspended';

  @override
  String get adminInstitutionsTitle => 'Institutions';

  @override
  String get adminInstitutionsEmpty => 'No institutions in this state';

  @override
  String get adminInstitutionStatusPending => 'Awaiting approval';

  @override
  String get adminInstitutionStatusActive => 'Approved';

  @override
  String get adminInstitutionStatusSuspended => 'Suspended';

  @override
  String get adminInstitutionStatusClosed => 'Closed';

  @override
  String get adminInstitutionReason => 'Reason';

  @override
  String get adminInstitutionUpdated => 'Institution updated';

  @override
  String get adminTicketsTitle => 'Support tickets';

  @override
  String get adminTicketsEmpty => 'No tickets in this state';

  @override
  String get adminTicketStatusOpen => 'Open';

  @override
  String get adminTicketStatusInReview => 'In review';

  @override
  String get adminTicketStatusResolved => 'Resolved';

  @override
  String get adminTicketStatusClosed => 'Closed';

  @override
  String get adminReply => 'Reply';

  @override
  String get adminInternalNote => 'Internal note';

  @override
  String get adminReplySent => 'Reply sent';

  @override
  String get adminCloseTicket => 'Close ticket';

  @override
  String get adminTicketClosed => 'Ticket closed';

  @override
  String get adminBookingsTitle => 'Bookings';

  @override
  String get adminBookingsAll => 'All';

  @override
  String get adminBookingsEmpty => 'No bookings in this state';

  @override
  String get adminBookingStatusRequested => 'Requested';

  @override
  String get adminBookingStatusConfirmed => 'Confirmed';

  @override
  String get adminBookingStatusInProgress => 'In progress';

  @override
  String get adminBookingStatusCompleted => 'Completed';

  @override
  String get adminBookingStatusCancelled => 'Cancelled';

  @override
  String get adminBookingStatusDeclined => 'Declined';

  @override
  String get adminBookingStatusNoShow => 'No show';

  @override
  String get adminPaymentsTitle => 'Payments and commission';

  @override
  String get adminDailyRevenue => 'Revenue, last 30 days';

  @override
  String get adminDailyRevenueEmpty => 'No bookings in the last 30 days';

  @override
  String adminBookingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bookings',
      one: '1 booking',
    );
    return '$_temp0';
  }

  @override
  String get errorEmailInvalid => 'That email address is not valid';

  @override
  String get errorPhoneInvalid =>
      'That phone number is not valid. Use international format, e.g. +201012345678';

  @override
  String get errorSignupDisabled =>
      'Sign-up is currently disabled on the server. Try later or contact support';

  @override
  String get errorServer =>
      'The server rejected the request. Try again, and tell us if it repeats';

  @override
  String get welcomeTagline => 'Trusted nursing care at home';

  @override
  String get welcomePointVerified => 'A verified nurse at your home';

  @override
  String get welcomePointFast => 'Book in a minute';

  @override
  String get welcomePointTrack => 'Track the visit as it happens';

  @override
  String get welcomeStart => 'Let\'s start';

  @override
  String get welcomeHaveAccount => 'I already have an account';

  @override
  String get welcomePointVerifiedDesc =>
      'Every nurse is verified before the first visit';

  @override
  String get welcomePointFastDesc =>
      'Pick the service and time, confirm in two steps';

  @override
  String get welcomePointTrackDesc =>
      'See when the nurse arrives and follow the visit';

  @override
  String get authCallbackWorking => 'Finishing up';

  @override
  String get authCallbackWorkingHint => 'One moment while we verify the link';

  @override
  String get authCallbackConfirmed => 'Your account is confirmed';

  @override
  String get authCallbackConfirmedHint =>
      'You can sign in now and book your first visit';

  @override
  String get authCallbackNewPassword => 'New password';

  @override
  String get authCallbackNewPasswordHint => 'Enter the new password twice';

  @override
  String get authCallbackPasswordSaved => 'Password changed';

  @override
  String get authCallbackPasswordSavedHint =>
      'You can sign in with the new password';

  @override
  String get authCallbackFailed => 'This link is invalid or has expired';

  @override
  String get authCallbackFailedHint =>
      'Request a new link from the sign-in screen';

  @override
  String get authCallbackBackToSignIn => 'Back to sign in';

  @override
  String get authCallbackGoHome => 'Continue';

  @override
  String get authPasswordConfirmLabel => 'Confirm password';

  @override
  String get authPasswordSave => 'Save password';

  @override
  String get authPasswordMismatch => 'The passwords do not match';
}
