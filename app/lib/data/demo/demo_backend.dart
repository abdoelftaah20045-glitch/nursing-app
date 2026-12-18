import '../../data/models/app_notification.dart';
import '../../data/models/availability_rule.dart';
import '../../data/models/booking_summary.dart';
import '../../data/models/institution_directory.dart';
import '../../data/models/nurse_profile.dart';
import '../../data/models/patient_address.dart';
import '../../data/models/patient_profile.dart';
import '../../data/models/profile.dart';
import '../../data/models/provider_match.dart';
import '../../data/models/provider_service_offer.dart';
import '../../data/models/review.dart';
import '../../data/models/service_catalog.dart';
import '../../data/models/user_role.dart';
import 'fake_auth_repository.dart';
import 'fake_bookings_repository.dart';
import 'fake_catalog_admin_repository.dart';
import 'fake_catalog_repository.dart';
import 'fake_commission_repository.dart';
import 'fake_complaints_repository.dart';
import 'fake_directory_repository.dart';
import 'fake_documents_repository.dart';
import 'fake_institution_repository.dart';
import 'fake_matching_repository.dart';
import 'fake_notifications_repository.dart';
import 'fake_nurse_repository.dart';
import 'fake_patient_repository.dart';
import 'fake_profile_repository.dart';
import 'fake_reviews_repository.dart';
import 'fake_storage_repository.dart';

/// وضع العرض التجريبي: نفس شاشات التطبيق، ببيانات محلية في الذاكرة.
/// يُستخدم فقط لما إعدادات Supabase مش موجودة، وكل شيء يرجع لحاله بمجرد
/// ضبط `SUPABASE_URL` و`SUPABASE_ANON_KEY` وقت البناء.
import 'demo_admin_console_repository.dart';

class DemoBackend {
  DemoBackend._();

  static final DemoBackend instance = DemoBackend._();

  /// حساب العرض الثابت: أي بريد وكلمة مرور يفتحونه.
  static const String userId = 'user-1';
  static const String email = 'demo@nursing.app';

  late final DemoAdminConsoleRepository adminConsole =
      DemoAdminConsoleRepository();

  late final FakeAuthRepository auth = FakeAuthRepository();
  late final FakeProfileRepository profiles = FakeProfileRepository(
    profiles: {
      userId: const Profile(
        id: userId,
        fullName: 'منى عبد الرحمن',
        phone: '+201000000000',
        locale: 'ar',
        isActive: true,
      ),
    },
    roles: {
      userId: const [UserRole.patient],
    },
  );

  late final FakeBookingsRepository bookings = FakeBookingsRepository(
    bookings: [
      BookingSummary(
        id: 'b1',
        bookingNumber: 'BK-1001',
        status: 'confirmed',
        bookingType: 'scheduled',
        priceMinor: 25000,
        currency: 'EGP',
        scheduledStart: DateTime.now().add(const Duration(days: 1, hours: 2)),
        scheduledEnd: DateTime.now().add(const Duration(days: 1, hours: 3)),
        serviceName: 'تغيير ضماد',
        providerName: 'ممرضة أمل حسن',
      ),
      BookingSummary(
        id: 'b2',
        bookingNumber: 'BK-1002',
        status: 'requested',
        bookingType: 'scheduled',
        priceMinor: 30000,
        currency: 'EGP',
        scheduledStart: DateTime.now().add(const Duration(days: 3, hours: 5)),
        scheduledEnd: DateTime.now().add(const Duration(days: 3, hours: 6)),
        serviceName: 'قياس ضغط وسكر',
        providerName: 'ممرض كريم فؤاد',
      ),
      BookingSummary(
        id: 'b3',
        bookingNumber: 'BK-0998',
        status: 'completed',
        bookingType: 'scheduled',
        priceMinor: 22000,
        currency: 'EGP',
        scheduledStart: DateTime.now().subtract(const Duration(days: 12)),
        scheduledEnd: DateTime.now().subtract(const Duration(days: 12)),
        serviceName: 'حقن عضلي',
        providerName: 'ممرضة سارة منير',
      ),
      BookingSummary(
        id: 'b4',
        bookingNumber: 'BK-0987',
        status: 'cancelled',
        bookingType: 'scheduled',
        priceMinor: 18000,
        currency: 'EGP',
        scheduledStart: DateTime.now().subtract(const Duration(days: 20)),
        scheduledEnd: DateTime.now().subtract(const Duration(days: 20)),
        serviceName: 'غيار جروح',
        providerName: 'ممرض كريم فؤاد',
      ),
    ],
  );

  late final FakePatientRepository patient = FakePatientRepository(
    profile: const PatientProfile(
      profileId: userId,
      bloodType: 'O+',
      allergies: 'بنسلين',
      chronicConditions: 'ضغط مرتفع',
      currentMedications: 'أملوديبين 5 مجم',
      emergencyContactName: 'أحمد عبد الرحمن',
      emergencyContactPhone: '+201111111111',
      medicalShareConsent: true,
    ),
    addresses: const [
      PatientAddress(
        id: 'addr-1',
        label: 'البيت',
        addressLine: 'شارع النيل 12، الدور 4',
        city: 'الإسكندرية',
        district: 'سموحة',
        latitude: 31.2001,
        longitude: 29.9187,
        accessNotes: 'الجرس معطل، اتصل عند الوصول',
        isDefault: true,
      ),
      PatientAddress(
        id: 'addr-2',
        label: 'بيت الوالدة',
        addressLine: 'شارع الجيش 8',
        city: 'الإسكندرية',
        district: 'العطارين',
        latitude: 31.19,
        longitude: 29.9,
      ),
    ],
  );

  late final FakeMatchingRepository matching = FakeMatchingRepository(
    matches: const [
      ProviderMatch(
        providerId: 'p1',
        displayName: 'ممرضة أمل حسن',
        headline: 'تمريض منزلي وخبرة ٨ سنوات',
        priceMinor: 25000,
        rating: 4.8,
        reviewsCount: 42,
        distanceBand: '0-2',
        isVerified: true,
        hasAvailability: true,
        matchScore: 4.2,
        matchReasons: ['verified', 'has_availability', 'rated', 'nearby'],
      ),
      ProviderMatch(
        providerId: 'p2',
        displayName: 'ممرض كريم فؤاد',
        headline: 'رعاية كبار السن والحالات المزمنة',
        priceMinor: 30000,
        rating: 4.5,
        reviewsCount: 18,
        distanceBand: '2-5',
        isVerified: true,
        hasAvailability: true,
        matchScore: 3.6,
        matchReasons: ['verified', 'has_availability', 'rated'],
      ),
      ProviderMatch(
        providerId: 'p3',
        displayName: 'ممرضة سارة منير',
        headline: 'حقن ومحاليل وتركيب كانيولا',
        priceMinor: 18000,
        rating: 4.9,
        reviewsCount: 63,
        distanceBand: '0-2',
        isVerified: true,
        hasAvailability: true,
        matchScore: 4.4,
        matchReasons: ['verified', 'has_availability', 'rated', 'nearby'],
      ),
      ProviderMatch(
        providerId: 'p4',
        displayName: 'ممرض محمود عبد الله',
        headline: 'غيار جروح وعناية بقدم السكري',
        priceMinor: 22000,
        rating: 4.2,
        reviewsCount: 11,
        distanceBand: '5-10',
        isVerified: true,
        hasAvailability: false,
        matchScore: 2.9,
        matchReasons: ['verified', 'rated'],
      ),
      ProviderMatch(
        providerId: 'p5',
        displayName: 'ممرضة هدى الشريف',
        headline: 'رعاية ما بعد الولادة والأطفال',
        priceMinor: 35000,
        rating: 4.7,
        reviewsCount: 27,
        distanceBand: '2-5',
        isVerified: true,
        hasAvailability: true,
        matchScore: 3.8,
        matchReasons: ['verified', 'has_availability', 'rated'],
      ),
      ProviderMatch(
        providerId: 'p6',
        displayName: 'ممرض يوسف عادل',
        headline: 'تحاليل منزلية ومتابعة ضغط وسكر',
        priceMinor: 20000,
        rating: 4.0,
        reviewsCount: 8,
        distanceBand: '5-10',
        isVerified: false,
        hasAvailability: true,
        matchScore: 2.4,
        matchReasons: ['has_availability', 'rated'],
      ),
      ProviderMatch(
        providerId: 'p7',
        displayName: 'ممرضة نهى سالم',
        headline: 'تمريض منزلي ورعاية مسنين',
        priceMinor: 28000,
        rating: 4.6,
        reviewsCount: 34,
        distanceBand: '0-2',
        isVerified: true,
        hasAvailability: false,
        matchScore: 3.2,
        matchReasons: ['verified', 'rated', 'nearby'],
      ),
      ProviderMatch(
        providerId: 'p8',
        displayName: 'ممرض طارق حسين',
        headline: 'علاج طبيعي وتمريض تأهيلي',
        priceMinor: 32000,
        rating: 4.3,
        reviewsCount: 15,
        distanceBand: '10+',
        isVerified: true,
        hasAvailability: true,
        matchScore: 2.7,
        matchReasons: ['verified', 'has_availability', 'rated'],
      ),
    ],
    offers: const [
      ProviderServiceOffer(
        providerServiceId: 'ps1',
        serviceId: 'svc-1',
        name: 'تغيير ضماد',
        priceMinor: 25000,
      ),
      ProviderServiceOffer(
        providerServiceId: 'ps2',
        serviceId: 'svc-2',
        name: 'حقن عضلي',
        priceMinor: 18000,
      ),
      ProviderServiceOffer(
        providerServiceId: 'ps3',
        serviceId: 'svc-3',
        name: 'قياس ضغط وسكر',
        priceMinor: 12000,
      ),
    ],
  );

  late final FakeCatalogRepository catalog = FakeCatalogRepository(
    categories: const [
      ServiceCategory(
        id: 'cat-1',
        nameAr: 'العناية بالجروح',
        nameEn: 'Wound care',
      ),
      ServiceCategory(
        id: 'cat-2',
        nameAr: 'الحقن والمحاليل',
        nameEn: 'Injections',
      ),
      ServiceCategory(
        id: 'cat-3',
        nameAr: 'رعاية كبار السن',
        nameEn: 'Elder care',
      ),
    ],
    services: const [
      CatalogService(
        id: 'svc-1',
        categoryId: 'cat-1',
        nameAr: 'تغيير ضماد',
        nameEn: 'Dressing change',
        descriptionAr: 'تنظيف الجرح وتغيير الضماد في المنزل.',
        durationMinutes: 30,
        minPriceMinor: 18000,
        providerCount: 14,
      ),
      CatalogService(
        id: 'svc-2',
        categoryId: 'cat-2',
        nameAr: 'حقن عضلي',
        nameEn: 'Intramuscular injection',
        durationMinutes: 15,
        minPriceMinor: 12000,
        providerCount: 21,
      ),
      CatalogService(
        id: 'svc-3',
        categoryId: 'cat-2',
        nameAr: 'قياس ضغط وسكر',
        nameEn: 'Blood pressure and sugar',
        durationMinutes: 20,
        minPriceMinor: 10000,
        providerCount: 18,
      ),
      CatalogService(
        id: 'svc-4',
        categoryId: 'cat-3',
        nameAr: 'رعاية مسنين بالوردية',
        nameEn: 'Elder care shift',
        durationMinutes: 240,
        minPriceMinor: 60000,
        providerCount: 9,
      ),
    ],
  );

  late final FakeDirectoryRepository directory = FakeDirectoryRepository(
    institutions: const [
      DirectoryInstitution(
        id: 'inst-1',
        name: 'وكالة النور للتمريض',
        type: 'agency',
        city: 'الإسكندرية',
        branchesCount: 2,
        nursesCount: 14,
        servicesCount: 6,
      ),
      DirectoryInstitution(
        id: 'inst-2',
        name: 'مستشفى الرحمة',
        type: 'hospital',
        city: 'القاهرة',
        branchesCount: 3,
        nursesCount: 38,
        servicesCount: 11,
      ),
      DirectoryInstitution(
        id: 'inst-3',
        name: 'مركز رعاية الحياة',
        type: 'agency',
        city: 'الإسكندرية',
        branchesCount: 1,
        nursesCount: 7,
        servicesCount: 4,
      ),
    ],
  );

  late final FakeNotificationsRepository notifications =
      FakeNotificationsRepository(
        items: [
          AppNotification(
            id: 'n1',
            category: 'booking_confirmed',
            titleKey: 'تم تأكيد زيارتك',
            createdAt: DateTime.now().subtract(const Duration(hours: 3)),
            bookingId: 'b1',
          ),
          AppNotification(
            id: 'n2',
            category: 'booking_reminder',
            titleKey: 'تذكير بزيارتك القادمة',
            createdAt: DateTime.now().subtract(const Duration(hours: 9)),
            bookingId: 'b1',
          ),
          AppNotification(
            id: 'n3',
            category: 'review_received',
            titleKey: 'شكرًا لتقييمك',
            createdAt: DateTime.now().subtract(const Duration(days: 3)),
            readAt: DateTime.now().subtract(const Duration(days: 2)),
          ),
        ],
      );

  late final FakeReviewsRepository reviews = FakeReviewsRepository(
    reviews: [
      Review(
        id: 'r1',
        bookingId: 'b3',
        providerId: 'p3',
        rating: 5,
        comment: 'دقيقة في المواعيد ومطمّنة جدًا.',
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
      ),
    ],
  );

  late final FakeCommissionRepository commission = FakeCommissionRepository();
  late final FakeComplaintsRepository complaints = FakeComplaintsRepository();
  late final FakeDocumentsRepository documents = FakeDocumentsRepository();
  late final FakeStorageRepository storage = FakeStorageRepository();
  late final FakeCatalogAdminRepository catalogAdmin =
      FakeCatalogAdminRepository();
  late final FakeInstitutionRepository institution =
      FakeInstitutionRepository();

  /// ملف الممرض للعرض (لو المستخدم جرّب دور الممرض في نسخة العرض).
  late final FakeNurseRepository nurse = FakeNurseRepository(
    providerId: 'p1',
    profile: const NurseProfile(
      providerId: 'p1',
      yearsExperience: 8,
      about: 'تمريض منزلي وخبرة في العناية بالجروح والحالات المزمنة.',
      verificationStatus: 'verified',
    ),
    credentials: const [
      NurseCredential(
        id: 'c1',
        kind: 'nursing_license',
        title: 'ترخيص تمريض',
        verificationStatus: 'approved',
      ),
    ],
    services: const [
      NurseServiceItem(
        providerServiceId: 'ps1',
        serviceId: 'svc-1',
        serviceName: 'تغيير ضماد',
        approvalStatus: 'approved',
        priceMinor: 25000,
      ),
    ],
    availability: const [
      AvailabilityRule(
        id: 'a1',
        providerId: 'p1',
        weekday: 6,
        startMinutes: 540,
        endMinutes: 1020,
        isActive: true,
      ),
    ],
  );
}
