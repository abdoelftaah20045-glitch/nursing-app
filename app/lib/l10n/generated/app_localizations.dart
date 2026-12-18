import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// اسم التطبيق كما يظهر في شاشة النظام
  ///
  /// In ar, this message translates to:
  /// **'خدمات التمريض'**
  String get appTitle;

  /// No description provided for @commonLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل…'**
  String get commonLoading;

  /// No description provided for @commonRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get commonSave;

  /// No description provided for @commonContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get commonContinue;

  /// No description provided for @commonBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get commonBack;

  /// No description provided for @commonEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد شيء بعد'**
  String get commonEmpty;

  /// No description provided for @commonOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت'**
  String get commonOffline;

  /// No description provided for @commonOfflineAction.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الاتصال وأعد المحاولة'**
  String get commonOfflineAction;

  /// No description provided for @authSignInTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get authSignInTitle;

  /// No description provided for @authTagline.
  ///
  /// In ar, this message translates to:
  /// **'رعاية تمريض موثوقة في بيتك'**
  String get authTagline;

  /// No description provided for @demoModeBanner.
  ///
  /// In ar, this message translates to:
  /// **'نسخة تجريبية — بيانات وهمية للعرض فقط'**
  String get demoModeBanner;

  /// No description provided for @authTermsNote.
  ///
  /// In ar, this message translates to:
  /// **'بالمتابعة أنت توافق على شروط الاستخدام وسياسة الخصوصية.'**
  String get authTermsNote;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'بالبريد الإلكتروني وكلمة المرور'**
  String get authSignInSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get authPasswordLabel;

  /// No description provided for @authSignInAction.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get authSignInAction;

  /// No description provided for @authSignUpLink.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب جديد'**
  String get authSignUpLink;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور'**
  String get authForgotPasswordLink;

  /// No description provided for @authSignUpTitle.
  ///
  /// In ar, this message translates to:
  /// **'حساب جديد'**
  String get authSignUpTitle;

  /// No description provided for @authSignUpSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بياناتك واختر نوع الحساب'**
  String get authSignUpSubtitle;

  /// No description provided for @authFullNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get authFullNameLabel;

  /// No description provided for @authPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get authPhoneLabel;

  /// No description provided for @authPhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: +201234567890'**
  String get authPhoneHint;

  /// No description provided for @authPhoneOptional.
  ///
  /// In ar, this message translates to:
  /// **'اختياري، ويُستخدم للتواصل فقط وليس لتسجيل الدخول'**
  String get authPhoneOptional;

  /// No description provided for @authAccountTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحساب'**
  String get authAccountTypeLabel;

  /// No description provided for @authAccountTypePatient.
  ///
  /// In ar, this message translates to:
  /// **'مريض أو من يطلب الرعاية'**
  String get authAccountTypePatient;

  /// No description provided for @authAccountTypeNurse.
  ///
  /// In ar, this message translates to:
  /// **'ممرض'**
  String get authAccountTypeNurse;

  /// No description provided for @authSignUpAction.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get authSignUpAction;

  /// No description provided for @authHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟ سجّل الدخول'**
  String get authHaveAccount;

  /// No description provided for @authResetTitle.
  ///
  /// In ar, this message translates to:
  /// **'استعادة كلمة المرور'**
  String get authResetTitle;

  /// No description provided for @authResetSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سنرسل رابط إعادة التعيين إلى بريدك'**
  String get authResetSubtitle;

  /// No description provided for @authResetAction.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرابط'**
  String get authResetAction;

  /// No description provided for @authResetSent.
  ///
  /// In ar, this message translates to:
  /// **'إذا كان البريد مسجّلًا فسيصلك رابط إعادة التعيين خلال دقائق'**
  String get authResetSent;

  /// No description provided for @authConfirmEmailTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد البريد الإلكتروني'**
  String get authConfirmEmailTitle;

  /// No description provided for @authConfirmEmailBody.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رسالة تأكيد إلى بريدك. افتح الرابط ثم سجّل الدخول.'**
  String get authConfirmEmailBody;

  /// No description provided for @authPasswordMinHint.
  ///
  /// In ar, this message translates to:
  /// **'٨ أحرف على الأقل'**
  String get authPasswordMinHint;

  /// No description provided for @validationRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get validationRequired;

  /// No description provided for @validationInvalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدًا إلكترونيًا صحيحًا'**
  String get validationInvalidEmail;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور قصيرة جدًا'**
  String get validationPasswordTooShort;

  /// No description provided for @validationInvalidPhone.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا دوليًا يبدأ بـ + ثم رمز الدولة'**
  String get validationInvalidPhone;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد أو كلمة المرور غير صحيحة'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailNotConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'البريد غير مؤكد. افتح رابط التأكيد أولًا.'**
  String get errorEmailNotConfirmed;

  /// No description provided for @errorEmailInUse.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد مسجّل بالفعل'**
  String get errorEmailInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور ضعيفة. استخدم ٨ أحرف على الأقل.'**
  String get errorWeakPassword;

  /// No description provided for @errorRateLimited.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر قليلًا ثم أعد المحاولة.'**
  String get errorRateLimited;

  /// No description provided for @errorNetwork.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الوصول إلى الخادم. تحقق من الاتصال.'**
  String get errorNetwork;

  /// No description provided for @errorUnexpected.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع'**
  String get errorUnexpected;

  /// No description provided for @errorNoRole.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد دور مرتبط بحسابك بعد'**
  String get errorNoRole;

  /// No description provided for @errorUnsupportedRole.
  ///
  /// In ar, this message translates to:
  /// **'هذا الدور غير مدعوم في هذه النسخة من التطبيق'**
  String get errorUnsupportedRole;

  /// No description provided for @errorConfigMissing.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الاتصال بالخادم غير موجودة في هذه النسخة'**
  String get errorConfigMissing;

  /// No description provided for @rolePatient.
  ///
  /// In ar, this message translates to:
  /// **'مريض'**
  String get rolePatient;

  /// No description provided for @roleNurse.
  ///
  /// In ar, this message translates to:
  /// **'ممرض'**
  String get roleNurse;

  /// No description provided for @roleAgencyStaff.
  ///
  /// In ar, this message translates to:
  /// **'موظف وكالة تمريض'**
  String get roleAgencyStaff;

  /// No description provided for @roleHospitalStaff.
  ///
  /// In ar, this message translates to:
  /// **'موظف مستشفى'**
  String get roleHospitalStaff;

  /// No description provided for @roleSuperAdmin.
  ///
  /// In ar, this message translates to:
  /// **'مشرف المنصة'**
  String get roleSuperAdmin;

  /// No description provided for @homeTitlePatient.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن ممرض'**
  String get homeTitlePatient;

  /// No description provided for @homeTitleNurse.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get homeTitleNurse;

  /// No description provided for @homeTitleAgency.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الوكالة'**
  String get homeTitleAgency;

  /// No description provided for @homeTitleHospital.
  ///
  /// In ar, this message translates to:
  /// **'لوحة المستشفى'**
  String get homeTitleHospital;

  /// No description provided for @homeTitleAdmin.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المنصة'**
  String get homeTitleAdmin;

  /// تحية الصفحة الرئيسية
  ///
  /// In ar, this message translates to:
  /// **'أهلًا {name}'**
  String homeWelcome(String name);

  /// No description provided for @homePlaceholderNotice.
  ///
  /// In ar, this message translates to:
  /// **'هذه الشاشة أساس المرحلة القادمة: الحجز والخدمات ستُبنى فوقها.'**
  String get homePlaceholderNotice;

  /// No description provided for @homeEmptyBookings.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حجوزات بعد'**
  String get homeEmptyBookings;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @homeCtaTitle.
  ///
  /// In ar, this message translates to:
  /// **'محتاج ممرض دلوقتي؟'**
  String get homeCtaTitle;

  /// No description provided for @homeCtaSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ممرض معتمد يوصلك البيت، بموعد تختاره وسعر واضح قبل الحجز.'**
  String get homeCtaSubtitle;

  /// No description provided for @homeCtaAction.
  ///
  /// In ar, this message translates to:
  /// **'اطلب ممرض الآن'**
  String get homeCtaAction;

  /// No description provided for @homeShortcutHomeNursing.
  ///
  /// In ar, this message translates to:
  /// **'تمريض منزلي'**
  String get homeShortcutHomeNursing;

  /// No description provided for @homeShortcutInjections.
  ///
  /// In ar, this message translates to:
  /// **'حقن ومحاليل'**
  String get homeShortcutInjections;

  /// No description provided for @homeShortcutInstitutions.
  ///
  /// In ar, this message translates to:
  /// **'المؤسسات'**
  String get homeShortcutInstitutions;

  /// No description provided for @homeShortcutBookings.
  ///
  /// In ar, this message translates to:
  /// **'حجوزاتي'**
  String get homeShortcutBookings;

  /// No description provided for @homeNextVisitTitle.
  ///
  /// In ar, this message translates to:
  /// **'زيارتك القادمة'**
  String get homeNextVisitTitle;

  /// No description provided for @homeNextVisitEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش زيارة قادمة — احجز لما تحتاج.'**
  String get homeNextVisitEmpty;

  /// No description provided for @homeTrackNote.
  ///
  /// In ar, this message translates to:
  /// **'تتبع الزيارة يظهر أثناء الزيارة المؤكدة فقط.'**
  String get homeTrackNote;

  /// No description provided for @homeViewBooking.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الحجز'**
  String get homeViewBooking;

  /// No description provided for @homeHealthTipTitle.
  ///
  /// In ar, this message translates to:
  /// **'نصيحة صحية'**
  String get homeHealthTipTitle;

  /// No description provided for @homePopularServices.
  ///
  /// In ar, this message translates to:
  /// **'خدمات شائعة'**
  String get homePopularServices;

  /// No description provided for @homeAvailableNurses.
  ///
  /// In ar, this message translates to:
  /// **'ممرضون متاحون الآن'**
  String get homeAvailableNurses;

  /// No description provided for @homeAvailableNursesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش ممرض متاح للحجز دلوقتي — جرّب البحث بعد شوية.'**
  String get homeAvailableNursesEmpty;

  /// No description provided for @homeRepeatBookings.
  ///
  /// In ar, this message translates to:
  /// **'احجز زيارة سابقة تاني'**
  String get homeRepeatBookings;

  /// No description provided for @homeSeeAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get homeSeeAll;

  /// No description provided for @homeFromPrice.
  ///
  /// In ar, this message translates to:
  /// **'من {price}'**
  String homeFromPrice(Object price);

  /// No description provided for @homeTrustedInstitutions.
  ///
  /// In ar, this message translates to:
  /// **'مؤسسات معتمدة'**
  String get homeTrustedInstitutions;

  /// No description provided for @homeInstitutionsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مؤسسات معتمدة في الدليل لسه.'**
  String get homeInstitutionsEmpty;

  /// No description provided for @homeNursesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} ممرض'**
  String homeNursesCount(Object count);

  /// No description provided for @homeHealthFileReady.
  ///
  /// In ar, this message translates to:
  /// **'ملفك الصحي جاهز'**
  String get homeHealthFileReady;

  /// No description provided for @homeHealthFileReadyHint.
  ///
  /// In ar, this message translates to:
  /// **'الممرض المعالج يشوف الحقول المهمة بعد قبول الحجز فقط.'**
  String get homeHealthFileReadyHint;

  /// No description provided for @homeHealthFileMissing.
  ///
  /// In ar, this message translates to:
  /// **'كمّل ملفك الصحي'**
  String get homeHealthFileMissing;

  /// No description provided for @homeHealthFileMissingHint.
  ///
  /// In ar, this message translates to:
  /// **'فصيلة الدم والحساسية بتساعد الممرض ياخد قرار أأمن.'**
  String get homeHealthFileMissingHint;

  /// No description provided for @homeHealthTipBody.
  ///
  /// In ar, this message translates to:
  /// **'اشرب مية كفاية على مدار اليوم، وامشي ٣٠ دقيقة، وخُد ضغطك وسكرك في نفس الوقت كل مرة عشان تقدر تقارن الأرقام صح.'**
  String get homeHealthTipBody;

  /// No description provided for @profileTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get profileTitle;

  /// No description provided for @profileFullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get profileFullName;

  /// No description provided for @profilePhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get profilePhone;

  /// No description provided for @profileEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get profileEmail;

  /// No description provided for @profileRole.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get profileRole;

  /// No description provided for @profileLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get profileLanguage;

  /// No description provided for @profileTheme.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get profileTheme;

  /// No description provided for @profileSignOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get profileSignOut;

  /// No description provided for @profileSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ'**
  String get profileSaved;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'نهاري'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'ليلي'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get themeSystem;

  /// No description provided for @splashLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من الحساب…'**
  String get splashLoading;

  /// No description provided for @unsupportedTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب غير مهيأ'**
  String get unsupportedTitle;

  /// No description provided for @unsupportedBody.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع إدارة المنصة لتفعيل دورك.'**
  String get unsupportedBody;

  /// No description provided for @onboardingTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكمل بياناتك'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج هذه البيانات لنعرف من نتحدث إليه ومن نرسل إليه الممرض.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingNurseNote.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك المهنية (الترخيص والمؤهلات والمستندات) في الخطوة التالية داخل حسابك.'**
  String get onboardingNurseNote;

  /// No description provided for @onboardingAction.
  ///
  /// In ar, this message translates to:
  /// **'حفظ ومتابعة'**
  String get onboardingAction;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @settingsAccount.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الحساب'**
  String get settingsAccount;

  /// No description provided for @settingsNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get settingsNotifications;

  /// No description provided for @settingsHelp.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة والدعم'**
  String get settingsHelp;

  /// No description provided for @settingsVersion.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار'**
  String get settingsVersion;

  /// No description provided for @notificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات'**
  String get notificationsEmpty;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In ar, this message translates to:
  /// **'تعليم الكل كمقروء'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsUnread.
  ///
  /// In ar, this message translates to:
  /// **'غير مقروء'**
  String get notificationsUnread;

  /// No description provided for @supportTitle.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة والدعم'**
  String get supportTitle;

  /// No description provided for @supportIntro.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مشكلتك وسيصلنا طلبك. لا تكتب تفاصيل طبية حساسة هنا.'**
  String get supportIntro;

  /// No description provided for @supportSubject.
  ///
  /// In ar, this message translates to:
  /// **'الموضوع'**
  String get supportSubject;

  /// No description provided for @supportDescription.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get supportDescription;

  /// No description provided for @supportCategory.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get supportCategory;

  /// No description provided for @supportSubmit.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get supportSubmit;

  /// No description provided for @supportSent.
  ///
  /// In ar, this message translates to:
  /// **'وصلنا طلبك. سنتواصل معك.'**
  String get supportSent;

  /// No description provided for @categoryServiceQuality.
  ///
  /// In ar, this message translates to:
  /// **'جودة الخدمة'**
  String get categoryServiceQuality;

  /// No description provided for @categorySafety.
  ///
  /// In ar, this message translates to:
  /// **'سلامة'**
  String get categorySafety;

  /// No description provided for @categoryBilling.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة'**
  String get categoryBilling;

  /// No description provided for @categoryConduct.
  ///
  /// In ar, this message translates to:
  /// **'سلوك'**
  String get categoryConduct;

  /// No description provided for @categoryTechnical.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة تقنية'**
  String get categoryTechnical;

  /// No description provided for @categoryOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get categoryOther;

  /// No description provided for @accountBlockedTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب موقوف'**
  String get accountBlockedTitle;

  /// No description provided for @accountBlockedBody.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع إدارة المنصة لمعرفة السبب.'**
  String get accountBlockedBody;

  /// No description provided for @notificationBookingRequested.
  ///
  /// In ar, this message translates to:
  /// **'طلب حجز جديد'**
  String get notificationBookingRequested;

  /// No description provided for @notificationBookingConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الحجز'**
  String get notificationBookingConfirmed;

  /// No description provided for @notificationBookingCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الحجز'**
  String get notificationBookingCancelled;

  /// No description provided for @notificationBookingCompleted.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت الخدمة'**
  String get notificationBookingCompleted;

  /// No description provided for @notificationAccountVerified.
  ///
  /// In ar, this message translates to:
  /// **'تم توثيق حسابك'**
  String get notificationAccountVerified;

  /// No description provided for @patientMedicalTitle.
  ///
  /// In ar, this message translates to:
  /// **'بياناتي الصحية'**
  String get patientMedicalTitle;

  /// No description provided for @medicalConsentTitle.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة المعلومات الطبية'**
  String get medicalConsentTitle;

  /// No description provided for @medicalConsentBody.
  ///
  /// In ar, this message translates to:
  /// **'بدون موافقتك، يرى الممرض اسمك وموعدك فقط.'**
  String get medicalConsentBody;

  /// No description provided for @medicalConsentSwitch.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على إظهار معلوماتي الطبية للممرض المعالج'**
  String get medicalConsentSwitch;

  /// No description provided for @medicalSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات الطبية'**
  String get medicalSectionTitle;

  /// No description provided for @fieldDateOfBirth.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get fieldDateOfBirth;

  /// No description provided for @fieldGender.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get fieldGender;

  /// No description provided for @genderFemale.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get genderMale;

  /// No description provided for @genderUnspecified.
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get genderUnspecified;

  /// No description provided for @fieldBloodType.
  ///
  /// In ar, this message translates to:
  /// **'فصيلة الدم'**
  String get fieldBloodType;

  /// No description provided for @fieldAllergies.
  ///
  /// In ar, this message translates to:
  /// **'الحساسية'**
  String get fieldAllergies;

  /// No description provided for @fieldChronic.
  ///
  /// In ar, this message translates to:
  /// **'أمراض مزمنة'**
  String get fieldChronic;

  /// No description provided for @fieldMedications.
  ///
  /// In ar, this message translates to:
  /// **'أدوية حالية'**
  String get fieldMedications;

  /// No description provided for @fieldMobility.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات الحركة'**
  String get fieldMobility;

  /// No description provided for @fieldNotesForProvider.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات للممرض'**
  String get fieldNotesForProvider;

  /// No description provided for @fieldEmergencyName.
  ///
  /// In ar, this message translates to:
  /// **'اسم شخص للطوارئ'**
  String get fieldEmergencyName;

  /// No description provided for @fieldEmergencyPhone.
  ///
  /// In ar, this message translates to:
  /// **'هاتف الطوارئ'**
  String get fieldEmergencyPhone;

  /// No description provided for @addressesTitle.
  ///
  /// In ar, this message translates to:
  /// **'عناوين الخدمة'**
  String get addressesTitle;

  /// No description provided for @addressEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عناوين بعد'**
  String get addressEmpty;

  /// No description provided for @addressAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عنوان'**
  String get addressAdd;

  /// No description provided for @addressLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم العنوان'**
  String get addressLabel;

  /// No description provided for @addressLine.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get addressLine;

  /// No description provided for @addressCity.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get addressCity;

  /// No description provided for @addressDistrict.
  ///
  /// In ar, this message translates to:
  /// **'الحي'**
  String get addressDistrict;

  /// No description provided for @addressAccessNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات الوصول'**
  String get addressAccessNotes;

  /// No description provided for @addressDefault.
  ///
  /// In ar, this message translates to:
  /// **'اجعله العنوان الافتراضي'**
  String get addressDefault;

  /// No description provided for @addressDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get addressDelete;

  /// No description provided for @bookingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'حجوزاتي'**
  String get bookingsTitle;

  /// No description provided for @bookingsUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'القادمة'**
  String get bookingsUpcoming;

  /// No description provided for @bookingsHistory.
  ///
  /// In ar, this message translates to:
  /// **'السابقة'**
  String get bookingsHistory;

  /// No description provided for @bookingsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حجوزات'**
  String get bookingsEmpty;

  /// No description provided for @bookingStatusRequested.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الموافقة'**
  String get bookingStatusRequested;

  /// No description provided for @bookingStatusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get bookingStatusConfirmed;

  /// No description provided for @bookingStatusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التنفيذ'**
  String get bookingStatusInProgress;

  /// No description provided for @bookingStatusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get bookingStatusCompleted;

  /// No description provided for @reviewsAction.
  ///
  /// In ar, this message translates to:
  /// **'قيّم الزيارة'**
  String get reviewsAction;

  /// No description provided for @reviewsDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييم الزيارة'**
  String get reviewsDialogTitle;

  /// No description provided for @reviewsComment.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات (اختياري)'**
  String get reviewsComment;

  /// No description provided for @reviewsSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال التقييم، شكرًا لك'**
  String get reviewsSaved;

  /// No description provided for @reviewsYourRating.
  ///
  /// In ar, this message translates to:
  /// **'تقييم {rating} من 5'**
  String reviewsYourRating(Object rating);

  /// No description provided for @bookingStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get bookingStatusCancelled;

  /// No description provided for @bookingStatusDeclined.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get bookingStatusDeclined;

  /// No description provided for @bookingStatusNoShow.
  ///
  /// In ar, this message translates to:
  /// **'لم يحضر'**
  String get bookingStatusNoShow;

  /// No description provided for @bookingTypeImmediate.
  ///
  /// In ar, this message translates to:
  /// **'فوري'**
  String get bookingTypeImmediate;

  /// No description provided for @bookingTypeScheduled.
  ///
  /// In ar, this message translates to:
  /// **'مجدول'**
  String get bookingTypeScheduled;

  /// No description provided for @bookingTypeShift.
  ///
  /// In ar, this message translates to:
  /// **'شيفت'**
  String get bookingTypeShift;

  /// No description provided for @bookingTypeRecurring.
  ///
  /// In ar, this message translates to:
  /// **'متكرر'**
  String get bookingTypeRecurring;

  /// No description provided for @patientHomeRequestService.
  ///
  /// In ar, this message translates to:
  /// **'اطلب خدمة تمريضية'**
  String get patientHomeRequestService;

  /// No description provided for @patientHomeRequestServiceBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر الخدمة والوقت والمكان من كتالوج الخدمات.'**
  String get patientHomeRequestServiceBody;

  /// No description provided for @patientHomeHealthProfile.
  ///
  /// In ar, this message translates to:
  /// **'بياناتي الصحية'**
  String get patientHomeHealthProfile;

  /// No description provided for @nurseProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملفي المهني'**
  String get nurseProfileTitle;

  /// No description provided for @nurseVerifiedBadge.
  ///
  /// In ar, this message translates to:
  /// **'موثّق'**
  String get nurseVerifiedBadge;

  /// No description provided for @nursePendingBadge.
  ///
  /// In ar, this message translates to:
  /// **'قيد التوثيق'**
  String get nursePendingBadge;

  /// No description provided for @nurseStatYears.
  ///
  /// In ar, this message translates to:
  /// **'سنوات الخبرة'**
  String get nurseStatYears;

  /// No description provided for @nurseStatServices.
  ///
  /// In ar, this message translates to:
  /// **'خدمات'**
  String get nurseStatServices;

  /// No description provided for @nurseStatCredentials.
  ///
  /// In ar, this message translates to:
  /// **'مؤهلات'**
  String get nurseStatCredentials;

  /// No description provided for @nurseNoProviderTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد ملف مهني بعد'**
  String get nurseNoProviderTitle;

  /// No description provided for @nurseNoProviderBody.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب ليس مرتبطًا بمقدّم خدمة من نوع ممرض. تواصل مع الإدارة.'**
  String get nurseNoProviderBody;

  /// No description provided for @verificationVerified.
  ///
  /// In ar, this message translates to:
  /// **'موثّق'**
  String get verificationVerified;

  /// No description provided for @verificationPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد التحقق'**
  String get verificationPending;

  /// No description provided for @verificationHint.
  ///
  /// In ar, this message translates to:
  /// **'التحقق تراجعه الإدارة بعد فحص المؤهلات والمستندات.'**
  String get verificationHint;

  /// No description provided for @fieldYearsExperience.
  ///
  /// In ar, this message translates to:
  /// **'سنوات الخبرة'**
  String get fieldYearsExperience;

  /// No description provided for @fieldAbout.
  ///
  /// In ar, this message translates to:
  /// **'نبذة عنك'**
  String get fieldAbout;

  /// No description provided for @fieldServiceRadius.
  ///
  /// In ar, this message translates to:
  /// **'نطاق التغطية (كم)'**
  String get fieldServiceRadius;

  /// No description provided for @fieldHomeVisits.
  ///
  /// In ar, this message translates to:
  /// **'زيارات منزلية'**
  String get fieldHomeVisits;

  /// No description provided for @fieldCenterVisits.
  ///
  /// In ar, this message translates to:
  /// **'زيارات في مركز'**
  String get fieldCenterVisits;

  /// No description provided for @credentialsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المؤهلات والتراخيص'**
  String get credentialsTitle;

  /// No description provided for @credentialsAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مؤهل'**
  String get credentialsAdd;

  /// No description provided for @credentialsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف أي مؤهل بعد'**
  String get credentialsEmpty;

  /// No description provided for @credentialTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسم المؤهل'**
  String get credentialTitle;

  /// No description provided for @credentialIssuer.
  ///
  /// In ar, this message translates to:
  /// **'جهة الإصدار'**
  String get credentialIssuer;

  /// No description provided for @credentialReference.
  ///
  /// In ar, this message translates to:
  /// **'رقم المرجع'**
  String get credentialReference;

  /// No description provided for @nurseServicesTitle.
  ///
  /// In ar, this message translates to:
  /// **'خدماتي وأسعاري'**
  String get nurseServicesTitle;

  /// No description provided for @nurseServicesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خدمات مرتبطة بحسابك بعد'**
  String get nurseServicesEmpty;

  /// No description provided for @serviceApproved.
  ///
  /// In ar, this message translates to:
  /// **'معتمدة'**
  String get serviceApproved;

  /// No description provided for @servicePending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الاعتماد'**
  String get servicePending;

  /// No description provided for @serviceRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة'**
  String get serviceRejected;

  /// No description provided for @serviceSuspended.
  ///
  /// In ar, this message translates to:
  /// **'موقوفة'**
  String get serviceSuspended;

  /// No description provided for @priceTitle.
  ///
  /// In ar, this message translates to:
  /// **'سعر الخدمة'**
  String get priceTitle;

  /// No description provided for @priceAmount.
  ///
  /// In ar, this message translates to:
  /// **'السعر (بالجنيه)'**
  String get priceAmount;

  /// No description provided for @priceEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل السعر'**
  String get priceEdit;

  /// No description provided for @priceNotSet.
  ///
  /// In ar, this message translates to:
  /// **'لم تحدد سعرًا بعد'**
  String get priceNotSet;

  /// No description provided for @nurseEarningsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أرباحي'**
  String get nurseEarningsTitle;

  /// No description provided for @nurseEarningsBody.
  ///
  /// In ar, this message translates to:
  /// **'صافي مستحقاتك من الخدمات المكتملة، بعد العمولة.'**
  String get nurseEarningsBody;

  /// No description provided for @nurseEarningsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خدمات مكتملة بعد'**
  String get nurseEarningsEmpty;

  /// No description provided for @bookingAccept.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get bookingAccept;

  /// No description provided for @bookingDecline.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get bookingDecline;

  /// No description provided for @bookingStart.
  ///
  /// In ar, this message translates to:
  /// **'بدء الخدمة'**
  String get bookingStart;

  /// No description provided for @bookingComplete.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء الخدمة'**
  String get bookingComplete;

  /// No description provided for @nurseAvatarChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الصورة'**
  String get nurseAvatarChange;

  /// No description provided for @nurseAvatarGallery.
  ///
  /// In ar, this message translates to:
  /// **'من المعرض'**
  String get nurseAvatarGallery;

  /// No description provided for @nurseAvatarCamera.
  ///
  /// In ar, this message translates to:
  /// **'بكاميرا الجهاز'**
  String get nurseAvatarCamera;

  /// No description provided for @nurseAvatarUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث صورتك'**
  String get nurseAvatarUpdated;

  /// No description provided for @nurseAvatarUploadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر رفع الصورة، حاول مرة أخرى'**
  String get nurseAvatarUploadFailed;

  /// No description provided for @availabilityTitle.
  ///
  /// In ar, this message translates to:
  /// **'أوقات العمل'**
  String get availabilityTitle;

  /// No description provided for @availabilityHint.
  ///
  /// In ar, this message translates to:
  /// **'الأوقات التي تستقبل فيها الحجوزات كل أسبوع.'**
  String get availabilityHint;

  /// No description provided for @availabilityEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تحدد أوقات عمل بعد'**
  String get availabilityEmpty;

  /// No description provided for @availabilityAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة وقت'**
  String get availabilityAdd;

  /// No description provided for @availabilityDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف الوقت'**
  String get availabilityDelete;

  /// No description provided for @availabilityWeekday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get availabilityWeekday;

  /// No description provided for @availabilitySaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ وقت العمل'**
  String get availabilitySaved;

  /// No description provided for @availabilityDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف وقت العمل'**
  String get availabilityDeleted;

  /// No description provided for @availabilityInvalidWindow.
  ///
  /// In ar, this message translates to:
  /// **'وقت النهاية يجب أن يكون بعد وقت البداية'**
  String get availabilityInvalidWindow;

  /// No description provided for @fieldFrom.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get fieldFrom;

  /// No description provided for @fieldTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get fieldTo;

  /// No description provided for @weekdaySunday.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get weekdaySunday;

  /// No description provided for @weekdayMonday.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get weekdaySaturday;

  /// No description provided for @credentialDocument.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق صورة المستند'**
  String get credentialDocument;

  /// No description provided for @credentialDocumentReady.
  ///
  /// In ar, this message translates to:
  /// **'تم اختيار صورة المستند'**
  String get credentialDocumentReady;

  /// No description provided for @credentialDocumentFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرفاق المستند'**
  String get credentialDocumentFailed;

  /// No description provided for @institutionRegisterTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل مؤسسة'**
  String get institutionRegisterTitle;

  /// No description provided for @institutionRegisterIntro.
  ///
  /// In ar, this message translates to:
  /// **'املأ بيانات مؤسستك. تبقى بحالة انتظار حتى يعتمدها المشرف العام.'**
  String get institutionRegisterIntro;

  /// No description provided for @institutionName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المؤسسة'**
  String get institutionName;

  /// No description provided for @institutionType.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get institutionType;

  /// No description provided for @institutionTypeAgency.
  ///
  /// In ar, this message translates to:
  /// **'وكالة تمريض'**
  String get institutionTypeAgency;

  /// No description provided for @institutionTypeHospital.
  ///
  /// In ar, this message translates to:
  /// **'مستشفى'**
  String get institutionTypeHospital;

  /// No description provided for @institutionContactEmail.
  ///
  /// In ar, this message translates to:
  /// **'بريد التواصل'**
  String get institutionContactEmail;

  /// No description provided for @institutionContactPhone.
  ///
  /// In ar, this message translates to:
  /// **'هاتف التواصل'**
  String get institutionContactPhone;

  /// No description provided for @institutionCity.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get institutionCity;

  /// No description provided for @institutionAddress.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get institutionAddress;

  /// No description provided for @institutionRegistered.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب تسجيل المؤسسة، وهو بانتظار الاعتماد'**
  String get institutionRegistered;

  /// No description provided for @institutionEntryNone.
  ///
  /// In ar, this message translates to:
  /// **'حسابك غير مرتبط بمؤسسة بعد'**
  String get institutionEntryNone;

  /// No description provided for @institutionProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملف المؤسسة'**
  String get institutionProfileTitle;

  /// No description provided for @institutionStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار اعتماد الإدارة'**
  String get institutionStatusPending;

  /// No description provided for @institutionStatusActive.
  ///
  /// In ar, this message translates to:
  /// **'معتمدة'**
  String get institutionStatusActive;

  /// No description provided for @commonDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get commonDelete;

  /// No description provided for @institutionBranches.
  ///
  /// In ar, this message translates to:
  /// **'الفروع'**
  String get institutionBranches;

  /// No description provided for @institutionBranchesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فروع بعد'**
  String get institutionBranchesEmpty;

  /// No description provided for @institutionAddBranch.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فرع'**
  String get institutionAddBranch;

  /// No description provided for @institutionBranchName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الفرع'**
  String get institutionBranchName;

  /// No description provided for @institutionTeam.
  ///
  /// In ar, this message translates to:
  /// **'الطاقم'**
  String get institutionTeam;

  /// No description provided for @institutionTeamEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد موظفون غيرك بعد'**
  String get institutionTeamEmpty;

  /// No description provided for @institutionAddStaff.
  ///
  /// In ar, this message translates to:
  /// **'إضافة موظف'**
  String get institutionAddStaff;

  /// No description provided for @institutionStaffEmail.
  ///
  /// In ar, this message translates to:
  /// **'بريد الموظف'**
  String get institutionStaffEmail;

  /// No description provided for @institutionStaffRole.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get institutionStaffRole;

  /// No description provided for @institutionStaffTitle.
  ///
  /// In ar, this message translates to:
  /// **'المسمّى الوظيفي'**
  String get institutionStaffTitle;

  /// No description provided for @institutionStaffAdded.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الموظف'**
  String get institutionStaffAdded;

  /// No description provided for @institutionStaffRemoved.
  ///
  /// In ar, this message translates to:
  /// **'تمت إزالة الموظف'**
  String get institutionStaffRemoved;

  /// No description provided for @institutionStaffEmailUnknown.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب مسجّل بهذا البريد'**
  String get institutionStaffEmailUnknown;

  /// No description provided for @institutionLastStaff.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن إزالة آخر موظف'**
  String get institutionLastStaff;

  /// No description provided for @institutionRoleOwner.
  ///
  /// In ar, this message translates to:
  /// **'مالك'**
  String get institutionRoleOwner;

  /// No description provided for @institutionShifts.
  ///
  /// In ar, this message translates to:
  /// **'الورديات'**
  String get institutionShifts;

  /// No description provided for @institutionShiftsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ورديات بعد'**
  String get institutionShiftsEmpty;

  /// No description provided for @institutionAddShift.
  ///
  /// In ar, this message translates to:
  /// **'إضافة وردية'**
  String get institutionAddShift;

  /// No description provided for @institutionShiftStaff.
  ///
  /// In ar, this message translates to:
  /// **'الموظف'**
  String get institutionShiftStaff;

  /// No description provided for @institutionShiftStart.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get institutionShiftStart;

  /// No description provided for @institutionShiftEnd.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get institutionShiftEnd;

  /// No description provided for @institutionCancelShift.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الوردية'**
  String get institutionCancelShift;

  /// No description provided for @institutionShiftCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get institutionShiftCancelled;

  /// No description provided for @institutionRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الخدمة'**
  String get institutionRequests;

  /// No description provided for @institutionRequestsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات خدمة'**
  String get institutionRequestsEmpty;

  /// No description provided for @institutionAssignNurse.
  ///
  /// In ar, this message translates to:
  /// **'إسناد ممرض'**
  String get institutionAssignNurse;

  /// No description provided for @institutionNursesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد ممرضون مسندون للمؤسسة'**
  String get institutionNursesEmpty;

  /// No description provided for @institutionRequestAssigned.
  ///
  /// In ar, this message translates to:
  /// **'تم إسناد الطلب'**
  String get institutionRequestAssigned;

  /// No description provided for @institutionAssignBooking.
  ///
  /// In ar, this message translates to:
  /// **'إسناد الحجز'**
  String get institutionAssignBooking;

  /// No description provided for @institutionAssignBookingIntro.
  ///
  /// In ar, this message translates to:
  /// **'اختر من طاقم مؤسستك من يتابع هذا الحجز. نقاط التتبع والملف الطبي لا تُفتح إلا للموظف المسند.'**
  String get institutionAssignBookingIntro;

  /// No description provided for @institutionAssignedTo.
  ///
  /// In ar, this message translates to:
  /// **'مسند إلى {name}'**
  String institutionAssignedTo(Object name);

  /// No description provided for @institutionUnassigned.
  ///
  /// In ar, this message translates to:
  /// **'غير مسند'**
  String get institutionUnassigned;

  /// No description provided for @institutionAssignSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الإسناد'**
  String get institutionAssignSaved;

  /// No description provided for @institutionSuggestNurse.
  ///
  /// In ar, this message translates to:
  /// **'اقترح ممرضًا'**
  String get institutionSuggestNurse;

  /// No description provided for @institutionSuggestEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد ممرض مناسب لهذا الطلب الآن'**
  String get institutionSuggestEmpty;

  /// No description provided for @institutionRequestNew.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get institutionRequestNew;

  /// No description provided for @institutionRequestAssignedStatus.
  ///
  /// In ar, this message translates to:
  /// **'مُسند'**
  String get institutionRequestAssignedStatus;

  /// No description provided for @institutionRequestScheduled.
  ///
  /// In ar, this message translates to:
  /// **'مجدول'**
  String get institutionRequestScheduled;

  /// No description provided for @institutionRequestCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get institutionRequestCompleted;

  /// No description provided for @institutionRequestCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get institutionRequestCancelled;

  /// No description provided for @institutionBookings.
  ///
  /// In ar, this message translates to:
  /// **'حجوزات المؤسسة'**
  String get institutionBookings;

  /// No description provided for @institutionBookingsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حجوزات للمؤسسة'**
  String get institutionBookingsEmpty;

  /// No description provided for @catalogTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات'**
  String get catalogTitle;

  /// No description provided for @catalogSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن خدمة'**
  String get catalogSearchHint;

  /// No description provided for @catalogEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خدمات مطابقة'**
  String get catalogEmpty;

  /// No description provided for @catalogAllCategories.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get catalogAllCategories;

  /// No description provided for @serviceDuration.
  ///
  /// In ar, this message translates to:
  /// **'المدة المتوقعة'**
  String get serviceDuration;

  /// No description provided for @serviceMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{count} دقيقة'**
  String serviceMinutes(Object count);

  /// No description provided for @serviceSupplies.
  ///
  /// In ar, this message translates to:
  /// **'مستلزمات يوفّرها المريض'**
  String get serviceSupplies;

  /// No description provided for @serviceLocations.
  ///
  /// In ar, this message translates to:
  /// **'مكان تقديم الخدمة'**
  String get serviceLocations;

  /// No description provided for @serviceRequiresDocument.
  ///
  /// In ar, this message translates to:
  /// **'يتطلب مستندًا طبيًا'**
  String get serviceRequiresDocument;

  /// No description provided for @serviceCredential.
  ///
  /// In ar, this message translates to:
  /// **'مؤهل مطلوب'**
  String get serviceCredential;

  /// No description provided for @serviceNoDescription.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد وصف لهذه الخدمة'**
  String get serviceNoDescription;

  /// No description provided for @locationHome.
  ///
  /// In ar, this message translates to:
  /// **'المنزل'**
  String get locationHome;

  /// No description provided for @locationCenter.
  ///
  /// In ar, this message translates to:
  /// **'المركز'**
  String get locationCenter;

  /// No description provided for @locationHospital.
  ///
  /// In ar, this message translates to:
  /// **'المستشفى'**
  String get locationHospital;

  /// No description provided for @searchTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن ممرض'**
  String get searchTitle;

  /// No description provided for @searchFindNurse.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن ممرض لهذه الخدمة'**
  String get searchFindNurse;

  /// No description provided for @searchSortLabel.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب'**
  String get searchSortLabel;

  /// No description provided for @searchSortBest.
  ///
  /// In ar, this message translates to:
  /// **'الأفضل مطابقة'**
  String get searchSortBest;

  /// No description provided for @searchSortPrice.
  ///
  /// In ar, this message translates to:
  /// **'الأقل سعرًا'**
  String get searchSortPrice;

  /// No description provided for @searchSortRating.
  ///
  /// In ar, this message translates to:
  /// **'الأعلى تقييمًا'**
  String get searchSortRating;

  /// No description provided for @searchMinRating.
  ///
  /// In ar, this message translates to:
  /// **'أقل تقييم'**
  String get searchMinRating;

  /// No description provided for @searchRatingAny.
  ///
  /// In ar, this message translates to:
  /// **'أي تقييم'**
  String get searchRatingAny;

  /// No description provided for @searchEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد ممرض مطابق لهذه المعايير'**
  String get searchEmpty;

  /// No description provided for @searchRatingValue.
  ///
  /// In ar, this message translates to:
  /// **'التقييم {rating} ({count} مراجعة)'**
  String searchRatingValue(Object count, Object rating);

  /// No description provided for @reasonVerified.
  ///
  /// In ar, this message translates to:
  /// **'موثّق'**
  String get reasonVerified;

  /// No description provided for @reasonAvailability.
  ///
  /// In ar, this message translates to:
  /// **'لديه أوقات متاحة'**
  String get reasonAvailability;

  /// No description provided for @searchBookAction.
  ///
  /// In ar, this message translates to:
  /// **'احجز الزيارة'**
  String get searchBookAction;

  /// No description provided for @searchResultsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} ممرض متاح'**
  String searchResultsCount(Object count);

  /// No description provided for @searchViewProfile.
  ///
  /// In ar, this message translates to:
  /// **'عرض الملف الكامل'**
  String get searchViewProfile;

  /// No description provided for @nursePublicTitle.
  ///
  /// In ar, this message translates to:
  /// **'بروفايل الممرض'**
  String get nursePublicTitle;

  /// No description provided for @nursePublicBook.
  ///
  /// In ar, this message translates to:
  /// **'احجز زيارة'**
  String get nursePublicBook;

  /// No description provided for @nursePublicMissing.
  ///
  /// In ar, this message translates to:
  /// **'مقدّم الخدمة ده مش متاح'**
  String get nursePublicMissing;

  /// No description provided for @nursePublicAbout.
  ///
  /// In ar, this message translates to:
  /// **'نبذة'**
  String get nursePublicAbout;

  /// No description provided for @nursePublicCredentials.
  ///
  /// In ar, this message translates to:
  /// **'الشهادات والدورات'**
  String get nursePublicCredentials;

  /// No description provided for @nursePublicServices.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات والأسعار'**
  String get nursePublicServices;

  /// No description provided for @nursePublicArea.
  ///
  /// In ar, this message translates to:
  /// **'مناطق العمل'**
  String get nursePublicArea;

  /// No description provided for @nursePublicAreaNote.
  ///
  /// In ar, this message translates to:
  /// **'مناطق تقريبية فقط — مفيش عنوان دقيق ولا موقع مباشر.'**
  String get nursePublicAreaNote;

  /// No description provided for @nursePublicReviews.
  ///
  /// In ar, this message translates to:
  /// **'تقييمات المرضى'**
  String get nursePublicReviews;

  /// No description provided for @nursePublicYears.
  ///
  /// In ar, this message translates to:
  /// **'سنوات الخبرة'**
  String get nursePublicYears;

  /// No description provided for @nursePublicVisits.
  ///
  /// In ar, this message translates to:
  /// **'زيارة مكتملة'**
  String get nursePublicVisits;

  /// No description provided for @nursePublicResponse.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الاستجابة'**
  String get nursePublicResponse;

  /// No description provided for @nursePublicMinutes.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقيقة'**
  String nursePublicMinutes(Object minutes);

  /// No description provided for @nursePublicVerified.
  ///
  /// In ar, this message translates to:
  /// **'موثّق'**
  String get nursePublicVerified;

  /// No description provided for @nursePublicPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد التحقق'**
  String get nursePublicPending;

  /// No description provided for @nursePublicAskPrice.
  ///
  /// In ar, this message translates to:
  /// **'اسأل عن السعر'**
  String get nursePublicAskPrice;

  /// No description provided for @earningsTitle.
  ///
  /// In ar, this message translates to:
  /// **'السجل المالي'**
  String get earningsTitle;

  /// No description provided for @earningsTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي صافي المستحق'**
  String get earningsTotal;

  /// No description provided for @earningsCompletedCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} زيارة مكتملة'**
  String earningsCompletedCount(Object count);

  /// No description provided for @earningsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش زيارات مكتملة لسه — أول زيارة تخلص هتظهر هنا'**
  String get earningsEmpty;

  /// No description provided for @bookingCreateTitle.
  ///
  /// In ar, this message translates to:
  /// **'حجز زيارة'**
  String get bookingCreateTitle;

  /// No description provided for @bookingCreateService.
  ///
  /// In ar, this message translates to:
  /// **'الخدمة'**
  String get bookingCreateService;

  /// No description provided for @bookingCreateTime.
  ///
  /// In ar, this message translates to:
  /// **'الموعد'**
  String get bookingCreateTime;

  /// No description provided for @bookingCreateSlotsHint.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد المتاحة عند الممرض — اختار واحد أو حدد وقت تاني'**
  String get bookingCreateSlotsHint;

  /// No description provided for @bookingCreateAddress.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get bookingCreateAddress;

  /// No description provided for @bookingCreateNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات للممرض (اختياري)'**
  String get bookingCreateNotes;

  /// No description provided for @bookingCreateSubmit.
  ///
  /// In ar, this message translates to:
  /// **'إرسال طلب الحجز'**
  String get bookingCreateSubmit;

  /// No description provided for @bookingCreateNoServices.
  ///
  /// In ar, this message translates to:
  /// **'مقدّم الخدمة ده مش بيقدّم خدمات متاحة للحجز حاليًا'**
  String get bookingCreateNoServices;

  /// No description provided for @bookingCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب الحجز، وفي انتظار قبول الممرض'**
  String get bookingCreated;

  /// No description provided for @bookingDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الحجز'**
  String get bookingDetailsTitle;

  /// No description provided for @bookingNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحجز'**
  String get bookingNumberLabel;

  /// No description provided for @bookingProviderLabel.
  ///
  /// In ar, this message translates to:
  /// **'مقدّم الخدمة'**
  String get bookingProviderLabel;

  /// No description provided for @bookingPriceLabel.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get bookingPriceLabel;

  /// No description provided for @bookingNursePhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الممرض'**
  String get bookingNursePhone;

  /// No description provided for @bookingNursePhoneLocked.
  ///
  /// In ar, this message translates to:
  /// **'يظهر بعد قبول الحجز'**
  String get bookingNursePhoneLocked;

  /// No description provided for @bookingNursePhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'الرقم متاح لصاحب الحجز بعد القبول وأثناء الزيارة فقط.'**
  String get bookingNursePhoneHint;

  /// No description provided for @reasonRated.
  ///
  /// In ar, this message translates to:
  /// **'له تقييمات'**
  String get reasonRated;

  /// No description provided for @reasonNearby.
  ///
  /// In ar, this message translates to:
  /// **'قريب منك'**
  String get reasonNearby;

  /// No description provided for @reasonHasPrice.
  ///
  /// In ar, this message translates to:
  /// **'له سعر محدد'**
  String get reasonHasPrice;

  /// No description provided for @commissionRulesTitle.
  ///
  /// In ar, this message translates to:
  /// **'قواعد العمولة'**
  String get commissionRulesTitle;

  /// No description provided for @commissionRulesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قواعد عمولة سارية'**
  String get commissionRulesEmpty;

  /// No description provided for @commissionRulesEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'بلا قاعدة سارية تكون العمولة صفرًا. أضف قاعدة لتحديد النسبة.'**
  String get commissionRulesEmptyHint;

  /// No description provided for @commissionAddRule.
  ///
  /// In ar, this message translates to:
  /// **'إضافة قاعدة'**
  String get commissionAddRule;

  /// No description provided for @commissionCloseRule.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get commissionCloseRule;

  /// No description provided for @commissionScope.
  ///
  /// In ar, this message translates to:
  /// **'النطاق'**
  String get commissionScope;

  /// No description provided for @commissionScopePlatform.
  ///
  /// In ar, this message translates to:
  /// **'كل المنصة'**
  String get commissionScopePlatform;

  /// No description provided for @commissionScopeKind.
  ///
  /// In ar, this message translates to:
  /// **'نوع مقدّم الخدمة'**
  String get commissionScopeKind;

  /// No description provided for @commissionScopeInstitution.
  ///
  /// In ar, this message translates to:
  /// **'مؤسسة'**
  String get commissionScopeInstitution;

  /// No description provided for @commissionScopeProvider.
  ///
  /// In ar, this message translates to:
  /// **'اتفاق خاص'**
  String get commissionScopeProvider;

  /// No description provided for @commissionProviderKind.
  ///
  /// In ar, this message translates to:
  /// **'نوع مقدّم الخدمة'**
  String get commissionProviderKind;

  /// No description provided for @commissionKindNurse.
  ///
  /// In ar, this message translates to:
  /// **'ممرض'**
  String get commissionKindNurse;

  /// No description provided for @commissionKindInstitution.
  ///
  /// In ar, this message translates to:
  /// **'مؤسسة'**
  String get commissionKindInstitution;

  /// No description provided for @commissionRatePercent.
  ///
  /// In ar, this message translates to:
  /// **'النسبة %'**
  String get commissionRatePercent;

  /// No description provided for @commissionRateHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 12.5 — تُحفظ كما تُدخل، بلا نسبة افتراضية'**
  String get commissionRateHint;

  /// No description provided for @commissionFixedFee.
  ///
  /// In ar, this message translates to:
  /// **'رسم ثابت (بالقروش)'**
  String get commissionFixedFee;

  /// No description provided for @commissionLabel.
  ///
  /// In ar, this message translates to:
  /// **'وصف القاعدة'**
  String get commissionLabel;

  /// No description provided for @commissionRateInvalid.
  ///
  /// In ar, this message translates to:
  /// **'النسبة يجب أن تكون بين 0 و100'**
  String get commissionRateInvalid;

  /// No description provided for @commissionRuleSaved.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة قاعدة العمولة'**
  String get commissionRuleSaved;

  /// No description provided for @commissionRuleClosed.
  ///
  /// In ar, this message translates to:
  /// **'تم إغلاق القاعدة'**
  String get commissionRuleClosed;

  /// No description provided for @commissionRateValue.
  ///
  /// In ar, this message translates to:
  /// **'النسبة {rate}%'**
  String commissionRateValue(Object rate);

  /// No description provided for @commissionAdminOnly.
  ///
  /// In ar, this message translates to:
  /// **'إدارة قواعد العمولة متاحة للمشرف العام فقط'**
  String get commissionAdminOnly;

  /// No description provided for @directoryTitle.
  ///
  /// In ar, this message translates to:
  /// **'دليل المؤسسات'**
  String get directoryTitle;

  /// No description provided for @directorySearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم المؤسسة أو المدينة'**
  String get directorySearchHint;

  /// No description provided for @directoryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مؤسسات معتمدة مطابقة'**
  String get directoryEmpty;

  /// No description provided for @directorySendRequest.
  ///
  /// In ar, this message translates to:
  /// **'طلب خدمة'**
  String get directorySendRequest;

  /// No description provided for @directoryRequestTitle.
  ///
  /// In ar, this message translates to:
  /// **'إرسال طلب خدمة'**
  String get directoryRequestTitle;

  /// No description provided for @directoryRequestNotes.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get directoryRequestNotes;

  /// No description provided for @directoryRequestSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الطلب إلى المؤسسة'**
  String get directoryRequestSent;

  /// No description provided for @directoryMyRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي للمؤسسات'**
  String get directoryMyRequests;

  /// No description provided for @directoryCounts.
  ///
  /// In ar, this message translates to:
  /// **'{nurses} ممرض · {services} خدمة'**
  String directoryCounts(Object nurses, Object services);

  /// No description provided for @areaTitle.
  ///
  /// In ar, this message translates to:
  /// **'منطقة عملي'**
  String get areaTitle;

  /// No description provided for @areaGovernorate.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة'**
  String get areaGovernorate;

  /// No description provided for @areaCity.
  ///
  /// In ar, this message translates to:
  /// **'المدينة أو الحي الرئيسي'**
  String get areaCity;

  /// No description provided for @areaNeighborhoods.
  ///
  /// In ar, this message translates to:
  /// **'الأحياء التي تغطيها'**
  String get areaNeighborhoods;

  /// No description provided for @areaNeighborhoodsHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الأحياء مفصولة بفاصلة'**
  String get areaNeighborhoodsHint;

  /// No description provided for @areaSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ منطقة العمل'**
  String get areaSaved;

  /// No description provided for @areaRequired.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة والمدينة مطلوبتان'**
  String get areaRequired;

  /// No description provided for @areaPrivacyNote.
  ///
  /// In ar, this message translates to:
  /// **'منطقة العمل وصف عام يظهر للمرضى. عنوان سكنك الدقيق لا يُعرض أبدًا، والموقع الحالي لا يُشارك إلا بموافقتك.'**
  String get areaPrivacyNote;

  /// No description provided for @areaShareLocation.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة موقعي الحالي'**
  String get areaShareLocation;

  /// No description provided for @areaShareHint.
  ///
  /// In ar, this message translates to:
  /// **'يُستخدم لحساب مسافة تقريبية فقط عند تفعيل التوفر، ويمكنك إيقافه في أي وقت.'**
  String get areaShareHint;

  /// No description provided for @areaLocationShared.
  ///
  /// In ar, this message translates to:
  /// **'تمت مشاركة موقعك'**
  String get areaLocationShared;

  /// No description provided for @areaLocationStopped.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف مشاركة الموقع'**
  String get areaLocationStopped;

  /// No description provided for @areaLocationDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح بالوصول للموقع'**
  String get areaLocationDenied;

  /// No description provided for @areaLocationDisabled.
  ///
  /// In ar, this message translates to:
  /// **'خدمة الموقع مغلقة في الجهاز'**
  String get areaLocationDisabled;

  /// No description provided for @areaLocationUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذر قراءة الموقع الآن'**
  String get areaLocationUnavailable;

  /// No description provided for @adminCatalogTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الكتالوج'**
  String get adminCatalogTitle;

  /// No description provided for @adminAddCategory.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فئة'**
  String get adminAddCategory;

  /// No description provided for @adminAddService.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خدمة'**
  String get adminAddService;

  /// No description provided for @adminCategory.
  ///
  /// In ar, this message translates to:
  /// **'الفئة'**
  String get adminCategory;

  /// No description provided for @adminNameAr.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالعربية'**
  String get adminNameAr;

  /// No description provided for @adminNameEn.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالإنجليزية'**
  String get adminNameEn;

  /// No description provided for @adminDurationMinutes.
  ///
  /// In ar, this message translates to:
  /// **'المدة بالدقائق'**
  String get adminDurationMinutes;

  /// No description provided for @adminRequiredFields.
  ///
  /// In ar, this message translates to:
  /// **'الاسم العربي والإنجليزي مطلوبان'**
  String get adminRequiredFields;

  /// No description provided for @adminCategorySaved.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الفئة'**
  String get adminCategorySaved;

  /// No description provided for @adminServiceSaved.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الخدمة'**
  String get adminServiceSaved;

  /// No description provided for @adminServiceUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث حالة الخدمة'**
  String get adminServiceUpdated;

  /// No description provided for @adminNeedCategoryFirst.
  ///
  /// In ar, this message translates to:
  /// **'أضف فئة أولًا'**
  String get adminNeedCategoryFirst;

  /// No description provided for @institutionServicesTitle.
  ///
  /// In ar, this message translates to:
  /// **'خدمات المؤسسة'**
  String get institutionServicesTitle;

  /// No description provided for @institutionServicesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف خدمات للمؤسسة بعد'**
  String get institutionServicesEmpty;

  /// No description provided for @institutionAddService.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خدمة'**
  String get institutionAddService;

  /// No description provided for @institutionServicesAllAdded.
  ///
  /// In ar, this message translates to:
  /// **'كل خدمات الكتالوج مضافة بالفعل'**
  String get institutionServicesAllAdded;

  /// No description provided for @institutionServiceAdded.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الخدمة للمؤسسة'**
  String get institutionServiceAdded;

  /// No description provided for @institutionServicePrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر الزيارة'**
  String get institutionServicePrice;

  /// No description provided for @institutionServiceSetPrice.
  ///
  /// In ar, this message translates to:
  /// **'تحديد السعر'**
  String get institutionServiceSetPrice;

  /// No description provided for @institutionServiceNoPrice.
  ///
  /// In ar, this message translates to:
  /// **'بلا سعر بعد'**
  String get institutionServiceNoPrice;

  /// No description provided for @institutionServicePriceSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ السعر'**
  String get institutionServicePriceSaved;

  /// No description provided for @institutionServicePriceInvalid.
  ///
  /// In ar, this message translates to:
  /// **'السعر غير صحيح'**
  String get institutionServicePriceInvalid;

  /// No description provided for @institutionDepartments.
  ///
  /// In ar, this message translates to:
  /// **'الأقسام'**
  String get institutionDepartments;

  /// No description provided for @institutionDepartmentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أقسام بعد'**
  String get institutionDepartmentsEmpty;

  /// No description provided for @institutionAddDepartment.
  ///
  /// In ar, this message translates to:
  /// **'إضافة قسم'**
  String get institutionAddDepartment;

  /// No description provided for @institutionDepartmentName.
  ///
  /// In ar, this message translates to:
  /// **'اسم القسم'**
  String get institutionDepartmentName;

  /// No description provided for @catalogFilterEligible.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات التي أستطيع تقديمها'**
  String get catalogFilterEligible;

  /// No description provided for @catalogEligible.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تقديمها'**
  String get catalogEligible;

  /// No description provided for @catalogNeedsCredential.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج مؤهلًا غير مسجّل عندك'**
  String get catalogNeedsCredential;

  /// No description provided for @catalogPendingApproval.
  ///
  /// In ar, this message translates to:
  /// **'تظهر بعد اعتماد حسابك'**
  String get catalogPendingApproval;

  /// No description provided for @searchDistanceBand.
  ///
  /// In ar, this message translates to:
  /// **'المسافة التقريبية: {band} كم'**
  String searchDistanceBand(Object band);

  /// No description provided for @areaShareTracking.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة نقاط التتبع أثناء الحجز'**
  String get areaShareTracking;

  /// No description provided for @areaShareTrackingHint.
  ///
  /// In ar, this message translates to:
  /// **'لو شغّلتها، المريض يشوف موقعك أثناء الحجز المؤكد فقط. أي حجز ينتهي تُمسح نقاطه فورًا.'**
  String get areaShareTrackingHint;

  /// No description provided for @areaTrackingOn.
  ///
  /// In ar, this message translates to:
  /// **'تم تشغيل مشاركة التتبع'**
  String get areaTrackingOn;

  /// No description provided for @areaTrackingOff.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف مشاركة التتبع'**
  String get areaTrackingOff;

  /// No description provided for @adminOverviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الأدمن'**
  String get adminOverviewTitle;

  /// No description provided for @adminStatProviders.
  ///
  /// In ar, this message translates to:
  /// **'مقدّمو الخدمة'**
  String get adminStatProviders;

  /// No description provided for @adminStatPendingVerification.
  ///
  /// In ar, this message translates to:
  /// **'مستندات بانتظار التوثيق'**
  String get adminStatPendingVerification;

  /// No description provided for @adminStatBookings.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الحجوزات'**
  String get adminStatBookings;

  /// No description provided for @adminStatGmv.
  ///
  /// In ar, this message translates to:
  /// **'قيمة الحجوزات'**
  String get adminStatGmv;

  /// No description provided for @adminStatRevenue.
  ///
  /// In ar, this message translates to:
  /// **'إيراد المنصة'**
  String get adminStatRevenue;

  /// No description provided for @adminStatTickets.
  ///
  /// In ar, this message translates to:
  /// **'تذاكر دعم مفتوحة'**
  String get adminStatTickets;

  /// No description provided for @adminPendingDocuments.
  ///
  /// In ar, this message translates to:
  /// **'مستندات بانتظار المراجعة'**
  String get adminPendingDocuments;

  /// No description provided for @adminPendingDocumentsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مستندات بانتظار المراجعة'**
  String get adminPendingDocumentsEmpty;

  /// No description provided for @adminApprove.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get adminApprove;

  /// No description provided for @adminReject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get adminReject;

  /// No description provided for @adminRejectReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get adminRejectReason;

  /// No description provided for @adminApproveDone.
  ///
  /// In ar, this message translates to:
  /// **'تم قبول المستند'**
  String get adminApproveDone;

  /// No description provided for @adminRejectDone.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض المستند'**
  String get adminRejectDone;

  /// No description provided for @adminActionFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تنفيذ العملية'**
  String get adminActionFailed;

  /// No description provided for @documentTypeNationalId.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة رقم قومي'**
  String get documentTypeNationalId;

  /// No description provided for @documentTypeNursingLicense.
  ///
  /// In ar, this message translates to:
  /// **'ترخيص تمريض'**
  String get documentTypeNursingLicense;

  /// No description provided for @documentTypeMedicalReport.
  ///
  /// In ar, this message translates to:
  /// **'تقرير طبي'**
  String get documentTypeMedicalReport;

  /// No description provided for @documentTypePrescription.
  ///
  /// In ar, this message translates to:
  /// **'روشتة'**
  String get documentTypePrescription;

  /// No description provided for @documentTypeOther.
  ///
  /// In ar, this message translates to:
  /// **'مستند آخر'**
  String get documentTypeOther;

  /// No description provided for @adminCurrencySuffix.
  ///
  /// In ar, this message translates to:
  /// **'ج.م'**
  String get adminCurrencySuffix;

  /// No description provided for @adminProvidersTitle.
  ///
  /// In ar, this message translates to:
  /// **'مقدّمو الخدمة'**
  String get adminProvidersTitle;

  /// No description provided for @adminProvidersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مقدّمو خدمة في هذه الحالة'**
  String get adminProvidersEmpty;

  /// No description provided for @adminProviderStatusApproved.
  ///
  /// In ar, this message translates to:
  /// **'معتمد'**
  String get adminProviderStatusApproved;

  /// No description provided for @adminProviderStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار المراجعة'**
  String get adminProviderStatusPending;

  /// No description provided for @adminProviderStatusSuspended.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get adminProviderStatusSuspended;

  /// No description provided for @adminProviderStatusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسوّدة'**
  String get adminProviderStatusDraft;

  /// No description provided for @adminSuspend.
  ///
  /// In ar, this message translates to:
  /// **'تعليق'**
  String get adminSuspend;

  /// No description provided for @adminSuspendReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب التعليق'**
  String get adminSuspendReason;

  /// No description provided for @adminProviderApproved.
  ///
  /// In ar, this message translates to:
  /// **'تم اعتماد مقدّم الخدمة'**
  String get adminProviderApproved;

  /// No description provided for @adminProviderSuspended.
  ///
  /// In ar, this message translates to:
  /// **'تم تعليق مقدّم الخدمة'**
  String get adminProviderSuspended;

  /// No description provided for @adminInstitutionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المؤسسات والاعتماد'**
  String get adminInstitutionsTitle;

  /// No description provided for @adminInstitutionsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مؤسسات في هذه الحالة'**
  String get adminInstitutionsEmpty;

  /// No description provided for @adminInstitutionStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الاعتماد'**
  String get adminInstitutionStatusPending;

  /// No description provided for @adminInstitutionStatusActive.
  ///
  /// In ar, this message translates to:
  /// **'معتمدة'**
  String get adminInstitutionStatusActive;

  /// No description provided for @adminInstitutionStatusSuspended.
  ///
  /// In ar, this message translates to:
  /// **'موقوفة'**
  String get adminInstitutionStatusSuspended;

  /// No description provided for @adminInstitutionStatusClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get adminInstitutionStatusClosed;

  /// No description provided for @adminInstitutionReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب التعليق'**
  String get adminInstitutionReason;

  /// No description provided for @adminInstitutionUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث حالة المؤسسة'**
  String get adminInstitutionUpdated;

  /// No description provided for @adminTicketsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذاكر الدعم'**
  String get adminTicketsTitle;

  /// No description provided for @adminTicketsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تذاكر في هذه الحالة'**
  String get adminTicketsEmpty;

  /// No description provided for @adminTicketStatusOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة'**
  String get adminTicketStatusOpen;

  /// No description provided for @adminTicketStatusInReview.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get adminTicketStatusInReview;

  /// No description provided for @adminTicketStatusResolved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحل'**
  String get adminTicketStatusResolved;

  /// No description provided for @adminTicketStatusClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get adminTicketStatusClosed;

  /// No description provided for @adminReply.
  ///
  /// In ar, this message translates to:
  /// **'رد'**
  String get adminReply;

  /// No description provided for @adminInternalNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة داخلية'**
  String get adminInternalNote;

  /// No description provided for @adminReplySent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الرد'**
  String get adminReplySent;

  /// No description provided for @adminCloseTicket.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق التذكرة'**
  String get adminCloseTicket;

  /// No description provided for @adminTicketClosed.
  ///
  /// In ar, this message translates to:
  /// **'تم إغلاق التذكرة'**
  String get adminTicketClosed;

  /// No description provided for @adminBookingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الحجوزات'**
  String get adminBookingsTitle;

  /// No description provided for @adminBookingsAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get adminBookingsAll;

  /// No description provided for @adminBookingsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حجوزات في هذه الحالة'**
  String get adminBookingsEmpty;

  /// No description provided for @adminBookingStatusRequested.
  ///
  /// In ar, this message translates to:
  /// **'طلب جديد'**
  String get adminBookingStatusRequested;

  /// No description provided for @adminBookingStatusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get adminBookingStatusConfirmed;

  /// No description provided for @adminBookingStatusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جاري'**
  String get adminBookingStatusInProgress;

  /// No description provided for @adminBookingStatusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get adminBookingStatusCompleted;

  /// No description provided for @adminBookingStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get adminBookingStatusCancelled;

  /// No description provided for @adminBookingStatusDeclined.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get adminBookingStatusDeclined;

  /// No description provided for @adminBookingStatusNoShow.
  ///
  /// In ar, this message translates to:
  /// **'لم يحضر'**
  String get adminBookingStatusNoShow;

  /// No description provided for @adminPaymentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المدفوعات والعمولة'**
  String get adminPaymentsTitle;

  /// No description provided for @adminDailyRevenue.
  ///
  /// In ar, this message translates to:
  /// **'إيراد آخر ٣٠ يومًا'**
  String get adminDailyRevenue;

  /// No description provided for @adminDailyRevenueEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حجوزات في آخر ٣٠ يومًا'**
  String get adminDailyRevenueEmpty;

  /// No description provided for @adminBookingsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{لا حجوزات} one{حجز واحد} two{حجزان} few{{count} حجوزات} many{{count} حجزًا} other{{count} حجز}}'**
  String adminBookingsCount(int count);

  /// No description provided for @errorEmailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني غير صالح'**
  String get errorEmailInvalid;

  /// No description provided for @errorPhoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم التليفون غير صالح. اكتبه بالصيغة الدولية مثل ‎+201012345678'**
  String get errorPhoneInvalid;

  /// No description provided for @errorSignupDisabled.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل متوقف حاليًا على الخادم. جرّب لاحقًا أو تواصل مع الدعم'**
  String get errorSignupDisabled;

  /// No description provided for @errorServer.
  ///
  /// In ar, this message translates to:
  /// **'الخادم رفض الطلب. جرّب تاني، ولو تكرر ابعتلنا التفاصيل'**
  String get errorServer;

  /// No description provided for @welcomeTagline.
  ///
  /// In ar, this message translates to:
  /// **'رعاية تمريض موثوقة في بيتك'**
  String get welcomeTagline;

  /// No description provided for @welcomePointVerified.
  ///
  /// In ar, this message translates to:
  /// **'ممرض موثّق في بيتك'**
  String get welcomePointVerified;

  /// No description provided for @welcomePointFast.
  ///
  /// In ar, this message translates to:
  /// **'احجز في دقيقة'**
  String get welcomePointFast;

  /// No description provided for @welcomePointTrack.
  ///
  /// In ar, this message translates to:
  /// **'تابع الزيارة لحظة بلحظة'**
  String get welcomePointTrack;

  /// No description provided for @welcomeStart.
  ///
  /// In ar, this message translates to:
  /// **'يلا نبدأ'**
  String get welcomeStart;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'عندي حساب — دخول'**
  String get welcomeHaveAccount;

  /// No description provided for @welcomePointVerifiedDesc.
  ///
  /// In ar, this message translates to:
  /// **'كل ممرض بيتوثّق قبل أول زيارة'**
  String get welcomePointVerifiedDesc;

  /// No description provided for @welcomePointFastDesc.
  ///
  /// In ar, this message translates to:
  /// **'اختار الخدمة والوقت وأكّد في خطوتين'**
  String get welcomePointFastDesc;

  /// No description provided for @welcomePointTrackDesc.
  ///
  /// In ar, this message translates to:
  /// **'تعرف الممرض وصل إمتى وتتابع الزيارة'**
  String get welcomePointTrackDesc;

  /// No description provided for @authCallbackWorking.
  ///
  /// In ar, this message translates to:
  /// **'بنجهّز حسابك'**
  String get authCallbackWorking;

  /// No description provided for @authCallbackWorkingHint.
  ///
  /// In ar, this message translates to:
  /// **'لحظة واحدة وبنأكّد الرابط'**
  String get authCallbackWorkingHint;

  /// No description provided for @authCallbackConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد حسابك'**
  String get authCallbackConfirmed;

  /// No description provided for @authCallbackConfirmedHint.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تدخل دلوقتي وتحجز أول زيارة'**
  String get authCallbackConfirmedHint;

  /// No description provided for @authCallbackNewPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة مرور جديدة'**
  String get authCallbackNewPassword;

  /// No description provided for @authCallbackNewPasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة المرور الجديدة مرتين'**
  String get authCallbackNewPasswordHint;

  /// No description provided for @authCallbackPasswordSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور'**
  String get authCallbackPasswordSaved;

  /// No description provided for @authCallbackPasswordSavedHint.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تدخل بكلمة المرور الجديدة'**
  String get authCallbackPasswordSavedHint;

  /// No description provided for @authCallbackFailed.
  ///
  /// In ar, this message translates to:
  /// **'الرابط مش صالح أو انتهت صلاحيته'**
  String get authCallbackFailed;

  /// No description provided for @authCallbackFailedHint.
  ///
  /// In ar, this message translates to:
  /// **'اطلب رابطًا جديدًا من شاشة الدخول'**
  String get authCallbackFailedHint;

  /// No description provided for @authCallbackBackToSignIn.
  ///
  /// In ar, this message translates to:
  /// **'رجوع للدخول'**
  String get authCallbackBackToSignIn;

  /// No description provided for @authCallbackGoHome.
  ///
  /// In ar, this message translates to:
  /// **'يلا ندخل'**
  String get authCallbackGoHome;

  /// No description provided for @authPasswordConfirmLabel.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get authPasswordConfirmLabel;

  /// No description provided for @authPasswordSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ كلمة المرور'**
  String get authPasswordSave;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتا المرور مش متطابقتين'**
  String get authPasswordMismatch;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'de', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
