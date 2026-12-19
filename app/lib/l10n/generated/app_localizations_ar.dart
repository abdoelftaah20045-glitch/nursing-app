// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'خدمات التمريض';

  @override
  String get commonLoading => 'جارٍ التحميل…';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonContinue => 'متابعة';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonEmpty => 'لا يوجد شيء بعد';

  @override
  String get commonOffline => 'لا يوجد اتصال بالإنترنت';

  @override
  String get commonOfflineAction => 'تحقق من الاتصال وأعد المحاولة';

  @override
  String get authSignInTitle => 'تسجيل الدخول';

  @override
  String get authTagline => 'رعاية تمريض موثوقة في بيتك';

  @override
  String get demoModeBanner => 'نسخة تجريبية — بيانات وهمية للعرض فقط';

  @override
  String get authTermsNote =>
      'بالمتابعة أنت توافق على شروط الاستخدام وسياسة الخصوصية.';

  @override
  String get authSignInSubtitle => 'بالبريد الإلكتروني وكلمة المرور';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authSignInAction => 'دخول';

  @override
  String get authSignUpLink => 'إنشاء حساب جديد';

  @override
  String get authForgotPasswordLink => 'نسيت كلمة المرور';

  @override
  String get authSignUpTitle => 'حساب جديد';

  @override
  String get authSignUpSubtitle => 'أدخل بياناتك واختر نوع الحساب';

  @override
  String get authFullNameLabel => 'الاسم الكامل';

  @override
  String get authPhoneLabel => 'رقم الهاتف';

  @override
  String get authPhoneHint => 'مثال: +201234567890';

  @override
  String get authPhoneOptional =>
      'اختياري، ويُستخدم للتواصل فقط وليس لتسجيل الدخول';

  @override
  String get authAccountTypeLabel => 'نوع الحساب';

  @override
  String get authAccountTypePatient => 'مريض أو من يطلب الرعاية';

  @override
  String get authAccountTypeNurse => 'ممرض';

  @override
  String get authSignUpAction => 'إنشاء الحساب';

  @override
  String get authHaveAccount => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get authResetTitle => 'استعادة كلمة المرور';

  @override
  String get authResetSubtitle => 'سنرسل رابط إعادة التعيين إلى بريدك';

  @override
  String get authResetAction => 'إرسال الرابط';

  @override
  String get authResetSent =>
      'إذا كان البريد مسجّلًا فسيصلك رابط إعادة التعيين خلال دقائق';

  @override
  String get authConfirmEmailTitle => 'تأكيد البريد الإلكتروني';

  @override
  String get authConfirmEmailBody =>
      'أرسلنا رسالة تأكيد إلى بريدك. افتح الرابط ثم سجّل الدخول.';

  @override
  String get authPasswordMinHint => '٨ أحرف على الأقل';

  @override
  String get validationRequired => 'هذا الحقل مطلوب';

  @override
  String get validationInvalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get validationPasswordTooShort => 'كلمة المرور قصيرة جدًا';

  @override
  String get validationInvalidPhone =>
      'أدخل رقمًا دوليًا يبدأ بـ + ثم رمز الدولة';

  @override
  String get errorInvalidCredentials => 'البريد أو كلمة المرور غير صحيحة';

  @override
  String get errorEmailNotConfirmed =>
      'البريد غير مؤكد. افتح رابط التأكيد أولًا.';

  @override
  String get errorEmailInUse => 'هذا البريد مسجّل بالفعل';

  @override
  String get errorWeakPassword => 'كلمة المرور ضعيفة. استخدم ٨ أحرف على الأقل.';

  @override
  String get errorRateLimited =>
      'عدد المحاولات كبير الآن، فلم يُنفَّذ الطلب. أعد المحاولة بعد قليل.';

  @override
  String get errorNetwork => 'تعذّر الوصول إلى الخادم. تحقق من الاتصال.';

  @override
  String get errorUnexpected => 'حدث خطأ غير متوقع';

  @override
  String get errorNoRole => 'لا يوجد دور مرتبط بحسابك بعد';

  @override
  String get errorUnsupportedRole =>
      'هذا الدور غير مدعوم في هذه النسخة من التطبيق';

  @override
  String get errorConfigMissing =>
      'إعدادات الاتصال بالخادم غير موجودة في هذه النسخة';

  @override
  String get rolePatient => 'مريض';

  @override
  String get roleNurse => 'ممرض';

  @override
  String get roleAgencyStaff => 'موظف وكالة تمريض';

  @override
  String get roleHospitalStaff => 'موظف مستشفى';

  @override
  String get roleSuperAdmin => 'مشرف المنصة';

  @override
  String get homeTitlePatient => 'ابحث عن ممرض';

  @override
  String get homeTitleNurse => 'طلباتي';

  @override
  String get homeTitleAgency => 'لوحة الوكالة';

  @override
  String get homeTitleHospital => 'لوحة المستشفى';

  @override
  String get homeTitleAdmin => 'إدارة المنصة';

  @override
  String homeWelcome(String name) {
    return 'أهلًا $name';
  }

  @override
  String get homePlaceholderNotice =>
      'هذه الشاشة أساس المرحلة القادمة: الحجز والخدمات ستُبنى فوقها.';

  @override
  String get homeEmptyBookings => 'لا توجد حجوزات بعد';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get homeCtaTitle => 'محتاج ممرض دلوقتي؟';

  @override
  String get homeCtaSubtitle =>
      'ممرض معتمد يوصلك البيت، بموعد تختاره وسعر واضح قبل الحجز.';

  @override
  String get homeCtaAction => 'اطلب ممرض الآن';

  @override
  String get homeShortcutHomeNursing => 'تمريض منزلي';

  @override
  String get homeShortcutInjections => 'حقن ومحاليل';

  @override
  String get homeShortcutInstitutions => 'المؤسسات';

  @override
  String get homeShortcutBookings => 'حجوزاتي';

  @override
  String get homeNextVisitTitle => 'زيارتك القادمة';

  @override
  String get homeNextVisitEmpty => 'مفيش زيارة قادمة — احجز لما تحتاج.';

  @override
  String get homeTrackNote => 'تتبع الزيارة يظهر أثناء الزيارة المؤكدة فقط.';

  @override
  String get homeViewBooking => 'تفاصيل الحجز';

  @override
  String get homeHealthTipTitle => 'نصيحة صحية';

  @override
  String get homePopularServices => 'خدمات شائعة';

  @override
  String get homeAvailableNurses => 'ممرضون متاحون الآن';

  @override
  String get homeAvailableNursesEmpty =>
      'مفيش ممرض متاح للحجز دلوقتي — جرّب البحث بعد شوية.';

  @override
  String get homeRepeatBookings => 'احجز زيارة سابقة تاني';

  @override
  String get homeSeeAll => 'الكل';

  @override
  String homeFromPrice(Object price) {
    return 'من $price';
  }

  @override
  String get homeTrustedInstitutions => 'مؤسسات معتمدة';

  @override
  String get homeInstitutionsEmpty => 'مفيش مؤسسات معتمدة في الدليل لسه.';

  @override
  String homeNursesCount(Object count) {
    return '$count ممرض';
  }

  @override
  String get homeHealthFileReady => 'ملفك الصحي جاهز';

  @override
  String get homeHealthFileReadyHint =>
      'الممرض المعالج يشوف الحقول المهمة بعد قبول الحجز فقط.';

  @override
  String get homeHealthFileMissing => 'كمّل ملفك الصحي';

  @override
  String get homeHealthFileMissingHint =>
      'فصيلة الدم والحساسية بتساعد الممرض ياخد قرار أأمن.';

  @override
  String get homeHealthTipBody =>
      'اشرب مية كفاية على مدار اليوم، وامشي ٣٠ دقيقة، وخُد ضغطك وسكرك في نفس الوقت كل مرة عشان تقدر تقارن الأرقام صح.';

  @override
  String get profileTitle => 'حسابي';

  @override
  String get profileFullName => 'الاسم الكامل';

  @override
  String get profilePhone => 'رقم الهاتف';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get profileRole => 'الدور';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileTheme => 'المظهر';

  @override
  String get profileSignOut => 'تسجيل الخروج';

  @override
  String get profileSaved => 'تم الحفظ';

  @override
  String get themeLight => 'نهاري';

  @override
  String get themeDark => 'ليلي';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get splashLoading => 'جارٍ التحقق من الحساب…';

  @override
  String get unsupportedTitle => 'الحساب غير مهيأ';

  @override
  String get unsupportedBody => 'تواصل مع إدارة المنصة لتفعيل دورك.';

  @override
  String get onboardingTitle => 'أكمل بياناتك';

  @override
  String get onboardingSubtitle =>
      'نحتاج هذه البيانات لنعرف من نتحدث إليه ومن نرسل إليه الممرض.';

  @override
  String get onboardingNurseNote =>
      'بياناتك المهنية (الترخيص والمؤهلات والمستندات) في الخطوة التالية داخل حسابك.';

  @override
  String get onboardingAction => 'حفظ ومتابعة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAccount => 'بيانات الحساب';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsHelp => 'المساعدة والدعم';

  @override
  String get settingsVersion => 'الإصدار';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmpty => 'لا توجد إشعارات';

  @override
  String get notificationsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsUnread => 'غير مقروء';

  @override
  String get supportTitle => 'المساعدة والدعم';

  @override
  String get supportIntro =>
      'اكتب مشكلتك وسيصلنا طلبك. لا تكتب تفاصيل طبية حساسة هنا.';

  @override
  String get supportSubject => 'الموضوع';

  @override
  String get supportDescription => 'التفاصيل';

  @override
  String get supportCategory => 'النوع';

  @override
  String get supportSubmit => 'إرسال';

  @override
  String get supportSent => 'وصلنا طلبك. سنتواصل معك.';

  @override
  String get categoryServiceQuality => 'جودة الخدمة';

  @override
  String get categorySafety => 'سلامة';

  @override
  String get categoryBilling => 'فاتورة';

  @override
  String get categoryConduct => 'سلوك';

  @override
  String get categoryTechnical => 'مشكلة تقنية';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get accountBlockedTitle => 'الحساب موقوف';

  @override
  String get accountBlockedBody => 'تواصل مع إدارة المنصة لمعرفة السبب.';

  @override
  String get notificationBookingRequested => 'طلب حجز جديد';

  @override
  String get notificationBookingConfirmed => 'تم تأكيد الحجز';

  @override
  String get notificationBookingCancelled => 'تم إلغاء الحجز';

  @override
  String get notificationBookingCompleted => 'اكتملت الخدمة';

  @override
  String get notificationAccountVerified => 'تم توثيق حسابك';

  @override
  String get patientMedicalTitle => 'بياناتي الصحية';

  @override
  String get medicalConsentTitle => 'مشاركة المعلومات الطبية';

  @override
  String get medicalConsentBody => 'بدون موافقتك، يرى الممرض اسمك وموعدك فقط.';

  @override
  String get medicalConsentSwitch =>
      'أوافق على إظهار معلوماتي الطبية للممرض المعالج';

  @override
  String get medicalSectionTitle => 'المعلومات الطبية';

  @override
  String get fieldDateOfBirth => 'تاريخ الميلاد';

  @override
  String get fieldGender => 'النوع';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderUnspecified => 'غير محدد';

  @override
  String get fieldBloodType => 'فصيلة الدم';

  @override
  String get fieldAllergies => 'الحساسية';

  @override
  String get fieldChronic => 'أمراض مزمنة';

  @override
  String get fieldMedications => 'أدوية حالية';

  @override
  String get fieldMobility => 'ملاحظات الحركة';

  @override
  String get fieldNotesForProvider => 'ملاحظات للممرض';

  @override
  String get fieldEmergencyName => 'اسم شخص للطوارئ';

  @override
  String get fieldEmergencyPhone => 'هاتف الطوارئ';

  @override
  String get addressesTitle => 'عناوين الخدمة';

  @override
  String get addressEmpty => 'لا توجد عناوين بعد';

  @override
  String get addressAdd => 'إضافة عنوان';

  @override
  String get addressLabel => 'اسم العنوان';

  @override
  String get addressLine => 'العنوان';

  @override
  String get addressCity => 'المدينة';

  @override
  String get addressDistrict => 'الحي';

  @override
  String get addressAccessNotes => 'ملاحظات الوصول';

  @override
  String get addressDefault => 'اجعله العنوان الافتراضي';

  @override
  String get addressDelete => 'حذف';

  @override
  String get bookingsTitle => 'حجوزاتي';

  @override
  String get bookingsUpcoming => 'القادمة';

  @override
  String get bookingsHistory => 'السابقة';

  @override
  String get bookingsEmpty => 'لا توجد حجوزات';

  @override
  String get bookingStatusRequested => 'بانتظار الموافقة';

  @override
  String get bookingStatusConfirmed => 'مؤكد';

  @override
  String get bookingStatusInProgress => 'جارٍ التنفيذ';

  @override
  String get bookingStatusCompleted => 'مكتمل';

  @override
  String get reviewsAction => 'قيّم الزيارة';

  @override
  String get reviewsDialogTitle => 'تقييم الزيارة';

  @override
  String get reviewsComment => 'ملاحظات (اختياري)';

  @override
  String get reviewsSaved => 'تم إرسال التقييم، شكرًا لك';

  @override
  String reviewsYourRating(Object rating) {
    return 'تقييم $rating من 5';
  }

  @override
  String get bookingStatusCancelled => 'ملغي';

  @override
  String get bookingStatusDeclined => 'مرفوض';

  @override
  String get bookingStatusNoShow => 'لم يحضر';

  @override
  String get bookingTypeImmediate => 'فوري';

  @override
  String get bookingTypeScheduled => 'مجدول';

  @override
  String get bookingTypeShift => 'شيفت';

  @override
  String get bookingTypeRecurring => 'متكرر';

  @override
  String get patientHomeRequestService => 'اطلب خدمة تمريضية';

  @override
  String get patientHomeRequestServiceBody =>
      'اختر الخدمة والوقت والمكان من كتالوج الخدمات.';

  @override
  String get patientHomeHealthProfile => 'بياناتي الصحية';

  @override
  String get nurseProfileTitle => 'ملفي المهني';

  @override
  String get nurseVerifiedBadge => 'موثّق';

  @override
  String get nursePendingBadge => 'قيد التوثيق';

  @override
  String get nurseStatYears => 'سنوات الخبرة';

  @override
  String get nurseStatServices => 'خدمات';

  @override
  String get nurseStatCredentials => 'مؤهلات';

  @override
  String get nurseNoProviderTitle => 'لا يوجد ملف مهني بعد';

  @override
  String get nurseNoProviderBody =>
      'هذا الحساب ليس مرتبطًا بمقدّم خدمة من نوع ممرض. تواصل مع الإدارة.';

  @override
  String get verificationVerified => 'موثّق';

  @override
  String get verificationPending => 'قيد التحقق';

  @override
  String get verificationHint =>
      'التحقق تراجعه الإدارة بعد فحص المؤهلات والمستندات.';

  @override
  String get fieldYearsExperience => 'سنوات الخبرة';

  @override
  String get fieldAbout => 'نبذة عنك';

  @override
  String get fieldServiceRadius => 'نطاق التغطية (كم)';

  @override
  String get fieldHomeVisits => 'زيارات منزلية';

  @override
  String get fieldCenterVisits => 'زيارات في مركز';

  @override
  String get credentialsTitle => 'المؤهلات والتراخيص';

  @override
  String get credentialsAdd => 'إضافة مؤهل';

  @override
  String get credentialsEmpty => 'لم تُضف أي مؤهل بعد';

  @override
  String get credentialTitle => 'اسم المؤهل';

  @override
  String get credentialIssuer => 'جهة الإصدار';

  @override
  String get credentialReference => 'رقم المرجع';

  @override
  String get nurseServicesTitle => 'خدماتي وأسعاري';

  @override
  String get nurseServicesEmpty => 'لا توجد خدمات مرتبطة بحسابك بعد';

  @override
  String get serviceApproved => 'معتمدة';

  @override
  String get servicePending => 'بانتظار الاعتماد';

  @override
  String get serviceRejected => 'مرفوضة';

  @override
  String get serviceSuspended => 'موقوفة';

  @override
  String get priceTitle => 'سعر الخدمة';

  @override
  String get priceAmount => 'السعر (بالجنيه)';

  @override
  String get priceEdit => 'تعديل السعر';

  @override
  String get priceNotSet => 'لم تحدد سعرًا بعد';

  @override
  String get nurseEarningsTitle => 'أرباحي';

  @override
  String get nurseEarningsBody =>
      'صافي مستحقاتك من الخدمات المكتملة، بعد العمولة.';

  @override
  String get nurseEarningsEmpty => 'لا توجد خدمات مكتملة بعد';

  @override
  String get bookingAccept => 'قبول';

  @override
  String get bookingDecline => 'رفض';

  @override
  String get bookingStart => 'بدء الخدمة';

  @override
  String get bookingComplete => 'إنهاء الخدمة';

  @override
  String get nurseAvatarChange => 'تغيير الصورة';

  @override
  String get nurseAvatarGallery => 'من المعرض';

  @override
  String get nurseAvatarCamera => 'بكاميرا الجهاز';

  @override
  String get nurseAvatarUpdated => 'تم تحديث صورتك';

  @override
  String get nurseAvatarUploadFailed => 'تعذر رفع الصورة، حاول مرة أخرى';

  @override
  String get availabilityTitle => 'أوقات العمل';

  @override
  String get availabilityHint => 'الأوقات التي تستقبل فيها الحجوزات كل أسبوع.';

  @override
  String get availabilityEmpty => 'لم تحدد أوقات عمل بعد';

  @override
  String get availabilityAdd => 'إضافة وقت';

  @override
  String get availabilityDelete => 'حذف الوقت';

  @override
  String get availabilityWeekday => 'اليوم';

  @override
  String get availabilitySaved => 'تم حفظ وقت العمل';

  @override
  String get availabilityDeleted => 'تم حذف وقت العمل';

  @override
  String get availabilityInvalidWindow =>
      'وقت النهاية يجب أن يكون بعد وقت البداية';

  @override
  String get fieldFrom => 'من';

  @override
  String get fieldTo => 'إلى';

  @override
  String get weekdaySunday => 'الأحد';

  @override
  String get weekdayMonday => 'الاثنين';

  @override
  String get weekdayTuesday => 'الثلاثاء';

  @override
  String get weekdayWednesday => 'الأربعاء';

  @override
  String get weekdayThursday => 'الخميس';

  @override
  String get weekdayFriday => 'الجمعة';

  @override
  String get weekdaySaturday => 'السبت';

  @override
  String get credentialDocument => 'إرفاق صورة المستند';

  @override
  String get credentialDocumentReady => 'تم اختيار صورة المستند';

  @override
  String get credentialDocumentFailed => 'تعذر إرفاق المستند';

  @override
  String get institutionRegisterTitle => 'تسجيل مؤسسة';

  @override
  String get institutionRegisterIntro =>
      'املأ بيانات مؤسستك. تبقى بحالة انتظار حتى يعتمدها المشرف العام.';

  @override
  String get institutionName => 'اسم المؤسسة';

  @override
  String get institutionType => 'النوع';

  @override
  String get institutionTypeAgency => 'وكالة تمريض';

  @override
  String get institutionTypeHospital => 'مستشفى';

  @override
  String get institutionContactEmail => 'بريد التواصل';

  @override
  String get institutionContactPhone => 'هاتف التواصل';

  @override
  String get institutionCity => 'المدينة';

  @override
  String get institutionAddress => 'العنوان';

  @override
  String get institutionRegistered =>
      'تم إرسال طلب تسجيل المؤسسة، وهو بانتظار الاعتماد';

  @override
  String get institutionEntryNone => 'حسابك غير مرتبط بمؤسسة بعد';

  @override
  String get institutionProfileTitle => 'ملف المؤسسة';

  @override
  String get institutionStatusPending => 'بانتظار اعتماد الإدارة';

  @override
  String get institutionStatusActive => 'معتمدة';

  @override
  String get commonDelete => 'حذف';

  @override
  String get institutionBranches => 'الفروع';

  @override
  String get institutionBranchesEmpty => 'لا توجد فروع بعد';

  @override
  String get institutionAddBranch => 'إضافة فرع';

  @override
  String get institutionBranchName => 'اسم الفرع';

  @override
  String get institutionTeam => 'الطاقم';

  @override
  String get institutionTeamEmpty => 'لا يوجد موظفون غيرك بعد';

  @override
  String get institutionAddStaff => 'إضافة موظف';

  @override
  String get institutionStaffEmail => 'بريد الموظف';

  @override
  String get institutionStaffRole => 'الدور';

  @override
  String get institutionStaffTitle => 'المسمّى الوظيفي';

  @override
  String get institutionStaffAdded => 'تمت إضافة الموظف';

  @override
  String get institutionStaffRemoved => 'تمت إزالة الموظف';

  @override
  String get institutionStaffEmailUnknown => 'لا يوجد حساب مسجّل بهذا البريد';

  @override
  String get institutionLastStaff => 'لا يمكن إزالة آخر موظف';

  @override
  String get institutionRoleOwner => 'مالك';

  @override
  String get institutionShifts => 'الورديات';

  @override
  String get institutionShiftsEmpty => 'لا توجد ورديات بعد';

  @override
  String get institutionAddShift => 'إضافة وردية';

  @override
  String get institutionShiftStaff => 'الموظف';

  @override
  String get institutionShiftStart => 'من';

  @override
  String get institutionShiftEnd => 'إلى';

  @override
  String get institutionCancelShift => 'إلغاء الوردية';

  @override
  String get institutionShiftCancelled => 'ملغاة';

  @override
  String get institutionRequests => 'طلبات الخدمة';

  @override
  String get institutionRequestsEmpty => 'لا توجد طلبات خدمة';

  @override
  String get institutionAssignNurse => 'إسناد ممرض';

  @override
  String get institutionNursesEmpty => 'لا يوجد ممرضون مسندون للمؤسسة';

  @override
  String get institutionRequestAssigned => 'تم إسناد الطلب';

  @override
  String get institutionAssignBooking => 'إسناد الحجز';

  @override
  String get institutionAssignBookingIntro =>
      'اختر من طاقم مؤسستك من يتابع هذا الحجز. نقاط التتبع والملف الطبي لا تُفتح إلا للموظف المسند.';

  @override
  String institutionAssignedTo(Object name) {
    return 'مسند إلى $name';
  }

  @override
  String get institutionUnassigned => 'غير مسند';

  @override
  String get institutionAssignSaved => 'تم حفظ الإسناد';

  @override
  String get institutionSuggestNurse => 'اقترح ممرضًا';

  @override
  String get institutionSuggestEmpty => 'لا يوجد ممرض مناسب لهذا الطلب الآن';

  @override
  String get institutionRequestNew => 'جديد';

  @override
  String get institutionRequestAssignedStatus => 'مُسند';

  @override
  String get institutionRequestScheduled => 'مجدول';

  @override
  String get institutionRequestCompleted => 'مكتمل';

  @override
  String get institutionRequestCancelled => 'ملغى';

  @override
  String get institutionBookings => 'حجوزات المؤسسة';

  @override
  String get institutionBookingsEmpty => 'لا توجد حجوزات للمؤسسة';

  @override
  String get catalogTitle => 'الخدمات';

  @override
  String get catalogSearchHint => 'ابحث عن خدمة';

  @override
  String get catalogEmpty => 'لا توجد خدمات مطابقة';

  @override
  String get catalogAllCategories => 'الكل';

  @override
  String get serviceDuration => 'المدة المتوقعة';

  @override
  String serviceMinutes(Object count) {
    return '$count دقيقة';
  }

  @override
  String get serviceSupplies => 'مستلزمات يوفّرها المريض';

  @override
  String get serviceLocations => 'مكان تقديم الخدمة';

  @override
  String get serviceRequiresDocument => 'يتطلب مستندًا طبيًا';

  @override
  String get serviceCredential => 'مؤهل مطلوب';

  @override
  String get serviceNoDescription => 'لا يوجد وصف لهذه الخدمة';

  @override
  String get locationHome => 'المنزل';

  @override
  String get locationCenter => 'المركز';

  @override
  String get locationHospital => 'المستشفى';

  @override
  String get searchTitle => 'ابحث عن ممرض';

  @override
  String get searchFindNurse => 'ابحث عن ممرض لهذه الخدمة';

  @override
  String get searchSortLabel => 'الترتيب';

  @override
  String get searchSortBest => 'الأفضل مطابقة';

  @override
  String get searchSortPrice => 'الأقل سعرًا';

  @override
  String get searchSortRating => 'الأعلى تقييمًا';

  @override
  String get searchMinRating => 'أقل تقييم';

  @override
  String get searchRatingAny => 'أي تقييم';

  @override
  String get searchEmpty => 'لا يوجد ممرض مطابق لهذه المعايير';

  @override
  String searchRatingValue(Object count, Object rating) {
    return 'التقييم $rating ($count مراجعة)';
  }

  @override
  String get reasonVerified => 'موثّق';

  @override
  String get reasonAvailability => 'لديه أوقات متاحة';

  @override
  String get searchBookAction => 'احجز الزيارة';

  @override
  String searchResultsCount(Object count) {
    return '$count ممرض متاح';
  }

  @override
  String get searchViewProfile => 'عرض الملف الكامل';

  @override
  String get nursePublicTitle => 'بروفايل الممرض';

  @override
  String get nursePublicBook => 'احجز زيارة';

  @override
  String get nursePublicMissing => 'مقدّم الخدمة ده مش متاح';

  @override
  String get nursePublicAbout => 'نبذة';

  @override
  String get nursePublicCredentials => 'الشهادات والدورات';

  @override
  String get nursePublicServices => 'الخدمات والأسعار';

  @override
  String get nursePublicArea => 'مناطق العمل';

  @override
  String get nursePublicAreaNote =>
      'مناطق تقريبية فقط — مفيش عنوان دقيق ولا موقع مباشر.';

  @override
  String get nursePublicReviews => 'تقييمات المرضى';

  @override
  String get nursePublicYears => 'سنوات الخبرة';

  @override
  String get nursePublicVisits => 'زيارة مكتملة';

  @override
  String get nursePublicResponse => 'متوسط الاستجابة';

  @override
  String nursePublicMinutes(Object minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get nursePublicVerified => 'موثّق';

  @override
  String get nursePublicPending => 'قيد التحقق';

  @override
  String get nursePublicAskPrice => 'اسأل عن السعر';

  @override
  String get earningsTitle => 'السجل المالي';

  @override
  String get earningsTotal => 'إجمالي صافي المستحق';

  @override
  String earningsCompletedCount(Object count) {
    return '$count زيارة مكتملة';
  }

  @override
  String get earningsEmpty =>
      'مفيش زيارات مكتملة لسه — أول زيارة تخلص هتظهر هنا';

  @override
  String get bookingCreateTitle => 'حجز زيارة';

  @override
  String get bookingCreateService => 'الخدمة';

  @override
  String get bookingCreateTime => 'الموعد';

  @override
  String get bookingCreateSlotsHint =>
      'المواعيد المتاحة عند الممرض — اختار واحد أو حدد وقت تاني';

  @override
  String get bookingCreateAddress => 'العنوان';

  @override
  String get bookingCreateNotes => 'ملاحظات للممرض (اختياري)';

  @override
  String get bookingCreateSubmit => 'إرسال طلب الحجز';

  @override
  String get bookingCreateNoServices =>
      'مقدّم الخدمة ده مش بيقدّم خدمات متاحة للحجز حاليًا';

  @override
  String get bookingCreated => 'تم إرسال طلب الحجز، وفي انتظار قبول الممرض';

  @override
  String get bookingDetailsTitle => 'تفاصيل الحجز';

  @override
  String get bookingNumberLabel => 'رقم الحجز';

  @override
  String get bookingProviderLabel => 'مقدّم الخدمة';

  @override
  String get bookingPriceLabel => 'السعر';

  @override
  String get bookingNursePhone => 'رقم الممرض';

  @override
  String get bookingNursePhoneLocked => 'يظهر بعد قبول الحجز';

  @override
  String get bookingNursePhoneHint =>
      'الرقم متاح لصاحب الحجز بعد القبول وأثناء الزيارة فقط.';

  @override
  String get reasonRated => 'له تقييمات';

  @override
  String get reasonNearby => 'قريب منك';

  @override
  String get reasonHasPrice => 'له سعر محدد';

  @override
  String get commissionRulesTitle => 'قواعد العمولة';

  @override
  String get commissionRulesEmpty => 'لا توجد قواعد عمولة سارية';

  @override
  String get commissionRulesEmptyHint =>
      'بلا قاعدة سارية تكون العمولة صفرًا. أضف قاعدة لتحديد النسبة.';

  @override
  String get commissionAddRule => 'إضافة قاعدة';

  @override
  String get commissionCloseRule => 'إغلاق';

  @override
  String get commissionScope => 'النطاق';

  @override
  String get commissionScopePlatform => 'كل المنصة';

  @override
  String get commissionScopeKind => 'نوع مقدّم الخدمة';

  @override
  String get commissionScopeInstitution => 'مؤسسة';

  @override
  String get commissionScopeProvider => 'اتفاق خاص';

  @override
  String get commissionProviderKind => 'نوع مقدّم الخدمة';

  @override
  String get commissionKindNurse => 'ممرض';

  @override
  String get commissionKindInstitution => 'مؤسسة';

  @override
  String get commissionRatePercent => 'النسبة %';

  @override
  String get commissionRateHint =>
      'مثال: 12.5 — تُحفظ كما تُدخل، بلا نسبة افتراضية';

  @override
  String get commissionFixedFee => 'رسم ثابت (بالقروش)';

  @override
  String get commissionLabel => 'وصف القاعدة';

  @override
  String get commissionRateInvalid => 'النسبة يجب أن تكون بين 0 و100';

  @override
  String get commissionRuleSaved => 'تمت إضافة قاعدة العمولة';

  @override
  String get commissionRuleClosed => 'تم إغلاق القاعدة';

  @override
  String commissionRateValue(Object rate) {
    return 'النسبة $rate%';
  }

  @override
  String get commissionAdminOnly =>
      'إدارة قواعد العمولة متاحة للمشرف العام فقط';

  @override
  String get directoryTitle => 'دليل المؤسسات';

  @override
  String get directorySearchHint => 'ابحث باسم المؤسسة أو المدينة';

  @override
  String get directoryEmpty => 'لا توجد مؤسسات معتمدة مطابقة';

  @override
  String get directorySendRequest => 'طلب خدمة';

  @override
  String get directoryRequestTitle => 'إرسال طلب خدمة';

  @override
  String get directoryRequestNotes => 'تفاصيل الطلب';

  @override
  String get directoryRequestSent => 'تم إرسال الطلب إلى المؤسسة';

  @override
  String get directoryMyRequests => 'طلباتي للمؤسسات';

  @override
  String directoryCounts(Object nurses, Object services) {
    return '$nurses ممرض · $services خدمة';
  }

  @override
  String get areaTitle => 'منطقة عملي';

  @override
  String get areaGovernorate => 'المحافظة';

  @override
  String get areaCity => 'المدينة أو الحي الرئيسي';

  @override
  String get areaNeighborhoods => 'الأحياء التي تغطيها';

  @override
  String get areaNeighborhoodsHint => 'اكتب الأحياء مفصولة بفاصلة';

  @override
  String get areaSaved => 'تم حفظ منطقة العمل';

  @override
  String get areaRequired => 'المحافظة والمدينة مطلوبتان';

  @override
  String get areaPrivacyNote =>
      'منطقة العمل وصف عام يظهر للمرضى. عنوان سكنك الدقيق لا يُعرض أبدًا، والموقع الحالي لا يُشارك إلا بموافقتك.';

  @override
  String get areaShareLocation => 'مشاركة موقعي الحالي';

  @override
  String get areaShareHint =>
      'يُستخدم لحساب مسافة تقريبية فقط عند تفعيل التوفر، ويمكنك إيقافه في أي وقت.';

  @override
  String get areaLocationShared => 'تمت مشاركة موقعك';

  @override
  String get areaLocationStopped => 'تم إيقاف مشاركة الموقع';

  @override
  String get areaLocationDenied => 'لم يُسمح بالوصول للموقع';

  @override
  String get areaLocationDisabled => 'خدمة الموقع مغلقة في الجهاز';

  @override
  String get areaLocationUnavailable => 'تعذر قراءة الموقع الآن';

  @override
  String get adminCatalogTitle => 'إدارة الكتالوج';

  @override
  String get adminAddCategory => 'إضافة فئة';

  @override
  String get adminAddService => 'إضافة خدمة';

  @override
  String get adminCategory => 'الفئة';

  @override
  String get adminNameAr => 'الاسم بالعربية';

  @override
  String get adminNameEn => 'الاسم بالإنجليزية';

  @override
  String get adminDurationMinutes => 'المدة بالدقائق';

  @override
  String get adminRequiredFields => 'الاسم العربي والإنجليزي مطلوبان';

  @override
  String get adminCategorySaved => 'تمت إضافة الفئة';

  @override
  String get adminServiceSaved => 'تمت إضافة الخدمة';

  @override
  String get adminServiceUpdated => 'تم تحديث حالة الخدمة';

  @override
  String get adminNeedCategoryFirst => 'أضف فئة أولًا';

  @override
  String get institutionServicesTitle => 'خدمات المؤسسة';

  @override
  String get institutionServicesEmpty => 'لم تُضف خدمات للمؤسسة بعد';

  @override
  String get institutionAddService => 'إضافة خدمة';

  @override
  String get institutionServicesAllAdded => 'كل خدمات الكتالوج مضافة بالفعل';

  @override
  String get institutionServiceAdded => 'تمت إضافة الخدمة للمؤسسة';

  @override
  String get institutionServicePrice => 'سعر الزيارة';

  @override
  String get institutionServiceSetPrice => 'تحديد السعر';

  @override
  String get institutionServiceNoPrice => 'بلا سعر بعد';

  @override
  String get institutionServicePriceSaved => 'تم حفظ السعر';

  @override
  String get institutionServicePriceInvalid => 'السعر غير صحيح';

  @override
  String get institutionDepartments => 'الأقسام';

  @override
  String get institutionDepartmentsEmpty => 'لا توجد أقسام بعد';

  @override
  String get institutionAddDepartment => 'إضافة قسم';

  @override
  String get institutionDepartmentName => 'اسم القسم';

  @override
  String get catalogFilterEligible => 'الخدمات التي أستطيع تقديمها';

  @override
  String get catalogEligible => 'يمكنك تقديمها';

  @override
  String get catalogNeedsCredential => 'تحتاج مؤهلًا غير مسجّل عندك';

  @override
  String get catalogPendingApproval => 'تظهر بعد اعتماد حسابك';

  @override
  String searchDistanceBand(Object band) {
    return 'المسافة التقريبية: $band كم';
  }

  @override
  String get areaShareTracking => 'مشاركة نقاط التتبع أثناء الحجز';

  @override
  String get areaShareTrackingHint =>
      'لو شغّلتها، المريض يشوف موقعك أثناء الحجز المؤكد فقط. أي حجز ينتهي تُمسح نقاطه فورًا.';

  @override
  String get areaTrackingOn => 'تم تشغيل مشاركة التتبع';

  @override
  String get areaTrackingOff => 'تم إيقاف مشاركة التتبع';

  @override
  String get adminOverviewTitle => 'لوحة الأدمن';

  @override
  String get adminStatProviders => 'مقدّمو الخدمة';

  @override
  String get adminStatPendingVerification => 'مستندات بانتظار التوثيق';

  @override
  String get adminStatBookings => 'إجمالي الحجوزات';

  @override
  String get adminStatGmv => 'قيمة الحجوزات';

  @override
  String get adminStatRevenue => 'إيراد المنصة';

  @override
  String get adminStatTickets => 'تذاكر دعم مفتوحة';

  @override
  String get adminPendingDocuments => 'مستندات بانتظار المراجعة';

  @override
  String get adminPendingDocumentsEmpty => 'لا توجد مستندات بانتظار المراجعة';

  @override
  String get adminApprove => 'قبول';

  @override
  String get adminReject => 'رفض';

  @override
  String get adminRejectReason => 'سبب الرفض';

  @override
  String get adminApproveDone => 'تم قبول المستند';

  @override
  String get adminRejectDone => 'تم رفض المستند';

  @override
  String get adminActionFailed => 'تعذّر تنفيذ العملية';

  @override
  String get documentTypeNationalId => 'بطاقة رقم قومي';

  @override
  String get documentTypeNursingLicense => 'ترخيص تمريض';

  @override
  String get documentTypeMedicalReport => 'تقرير طبي';

  @override
  String get documentTypePrescription => 'روشتة';

  @override
  String get documentTypeOther => 'مستند آخر';

  @override
  String get adminCurrencySuffix => 'ج.م';

  @override
  String get adminProvidersTitle => 'مقدّمو الخدمة';

  @override
  String get adminProvidersEmpty => 'لا يوجد مقدّمو خدمة في هذه الحالة';

  @override
  String get adminProviderStatusApproved => 'معتمد';

  @override
  String get adminProviderStatusPending => 'بانتظار المراجعة';

  @override
  String get adminProviderStatusSuspended => 'موقوف';

  @override
  String get adminProviderStatusDraft => 'مسوّدة';

  @override
  String get adminSuspend => 'تعليق';

  @override
  String get adminSuspendReason => 'سبب التعليق';

  @override
  String get adminProviderApproved => 'تم اعتماد مقدّم الخدمة';

  @override
  String get adminProviderSuspended => 'تم تعليق مقدّم الخدمة';

  @override
  String get adminInstitutionsTitle => 'المؤسسات والاعتماد';

  @override
  String get adminInstitutionsEmpty => 'لا توجد مؤسسات في هذه الحالة';

  @override
  String get adminInstitutionStatusPending => 'بانتظار الاعتماد';

  @override
  String get adminInstitutionStatusActive => 'معتمدة';

  @override
  String get adminInstitutionStatusSuspended => 'موقوفة';

  @override
  String get adminInstitutionStatusClosed => 'مغلقة';

  @override
  String get adminInstitutionReason => 'سبب التعليق';

  @override
  String get adminInstitutionUpdated => 'تم تحديث حالة المؤسسة';

  @override
  String get adminTicketsTitle => 'تذاكر الدعم';

  @override
  String get adminTicketsEmpty => 'لا توجد تذاكر في هذه الحالة';

  @override
  String get adminTicketStatusOpen => 'مفتوحة';

  @override
  String get adminTicketStatusInReview => 'قيد المراجعة';

  @override
  String get adminTicketStatusResolved => 'تم الحل';

  @override
  String get adminTicketStatusClosed => 'مغلقة';

  @override
  String get adminReply => 'رد';

  @override
  String get adminInternalNote => 'ملاحظة داخلية';

  @override
  String get adminReplySent => 'تم إرسال الرد';

  @override
  String get adminCloseTicket => 'إغلاق التذكرة';

  @override
  String get adminTicketClosed => 'تم إغلاق التذكرة';

  @override
  String get adminBookingsTitle => 'متابعة الحجوزات';

  @override
  String get adminBookingsAll => 'الكل';

  @override
  String get adminBookingsEmpty => 'لا توجد حجوزات في هذه الحالة';

  @override
  String get adminBookingStatusRequested => 'طلب جديد';

  @override
  String get adminBookingStatusConfirmed => 'مؤكد';

  @override
  String get adminBookingStatusInProgress => 'جاري';

  @override
  String get adminBookingStatusCompleted => 'مكتمل';

  @override
  String get adminBookingStatusCancelled => 'ملغي';

  @override
  String get adminBookingStatusDeclined => 'مرفوض';

  @override
  String get adminBookingStatusNoShow => 'لم يحضر';

  @override
  String get adminPaymentsTitle => 'المدفوعات والعمولة';

  @override
  String get adminDailyRevenue => 'إيراد آخر ٣٠ يومًا';

  @override
  String get adminDailyRevenueEmpty => 'لا توجد حجوزات في آخر ٣٠ يومًا';

  @override
  String adminBookingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حجز',
      many: '$count حجزًا',
      few: '$count حجوزات',
      two: 'حجزان',
      one: 'حجز واحد',
      zero: 'لا حجوزات',
    );
    return '$_temp0';
  }

  @override
  String get errorEmailInvalid => 'البريد الإلكتروني غير صالح';

  @override
  String get errorPhoneInvalid =>
      'رقم التليفون غير صالح. اكتبه بالصيغة الدولية مثل ‎+201012345678';

  @override
  String get errorSignupDisabled =>
      'التسجيل متوقف حاليًا على الخادم. جرّب لاحقًا أو تواصل مع الدعم';

  @override
  String get errorServer =>
      'الخادم رفض الطلب. جرّب تاني، ولو تكرر ابعتلنا التفاصيل';

  @override
  String get welcomeTagline => 'رعاية تمريض موثوقة في بيتك';

  @override
  String get welcomePointVerified => 'ممرض موثّق في بيتك';

  @override
  String get welcomePointFast => 'احجز في دقيقة';

  @override
  String get welcomePointTrack => 'تابع الزيارة لحظة بلحظة';

  @override
  String get welcomeStart => 'يلا نبدأ';

  @override
  String get welcomeHaveAccount => 'عندي حساب — دخول';

  @override
  String get welcomePointVerifiedDesc => 'كل ممرض بيتوثّق قبل أول زيارة';

  @override
  String get welcomePointFastDesc => 'اختار الخدمة والوقت وأكّد في خطوتين';

  @override
  String get welcomePointTrackDesc => 'تعرف الممرض وصل إمتى وتتابع الزيارة';

  @override
  String get authCallbackWorking => 'بنجهّز حسابك';

  @override
  String get authCallbackWorkingHint => 'لحظة واحدة وبنأكّد الرابط';

  @override
  String get authCallbackConfirmed => 'تم تأكيد حسابك';

  @override
  String get authCallbackConfirmedHint => 'تقدر تدخل دلوقتي وتحجز أول زيارة';

  @override
  String get authCallbackNewPassword => 'كلمة مرور جديدة';

  @override
  String get authCallbackNewPasswordHint => 'اكتب كلمة المرور الجديدة مرتين';

  @override
  String get authCallbackPasswordSaved => 'تم تغيير كلمة المرور';

  @override
  String get authCallbackPasswordSavedHint => 'تقدر تدخل بكلمة المرور الجديدة';

  @override
  String get authCallbackFailed => 'الرابط مش صالح أو انتهت صلاحيته';

  @override
  String get authCallbackFailedHint => 'اطلب رابطًا جديدًا من شاشة الدخول';

  @override
  String get authCallbackBackToSignIn => 'رجوع للدخول';

  @override
  String get authCallbackGoHome => 'يلا ندخل';

  @override
  String get authPasswordConfirmLabel => 'تأكيد كلمة المرور';

  @override
  String get authPasswordSave => 'حفظ كلمة المرور';

  @override
  String get authPasswordMismatch => 'كلمتا المرور مش متطابقتين';
}
