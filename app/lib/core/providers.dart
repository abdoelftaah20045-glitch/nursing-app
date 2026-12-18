import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/bookings_repository.dart';
import '../data/repositories/nurse_repository.dart';
import '../data/repositories/patient_repository.dart';
import '../data/repositories/supabase_nurse_repository.dart';
import '../data/repositories/supabase_bookings_repository.dart';
import '../data/repositories/supabase_patient_repository.dart';
import '../data/repositories/complaints_repository.dart';
import '../data/repositories/notifications_repository.dart';
import '../data/repositories/supabase_complaints_repository.dart';
import '../data/repositories/supabase_notifications_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/supabase_auth_repository.dart';
import '../data/repositories/supabase_profile_repository.dart';
import '../data/demo/demo_backend.dart';
import '../data/demo/demo_public_profile_repository.dart';
import '../data/repositories/public_profile_repository.dart';
import '../data/repositories/supabase_public_profile_repository.dart';
import 'config/app_environment.dart';
import '../data/repositories/admin_console_repository.dart';
import '../data/repositories/catalog_admin_repository.dart';
import '../data/repositories/catalog_repository.dart';
import '../data/repositories/reviews_repository.dart';
import '../data/repositories/supabase_reviews_repository.dart';
import '../data/repositories/supabase_admin_console_repository.dart';
import '../data/repositories/supabase_catalog_admin_repository.dart';
import '../data/repositories/commission_repository.dart';
import '../data/repositories/supabase_commission_repository.dart';
import '../data/repositories/matching_repository.dart';
import '../data/repositories/supabase_matching_repository.dart';
import '../data/repositories/directory_repository.dart';
import '../data/repositories/documents_repository.dart';
import '../data/repositories/supabase_directory_repository.dart';
import '../data/repositories/supabase_catalog_repository.dart';
import '../data/repositories/institution_repository.dart';
import '../data/repositories/supabase_institution_repository.dart';
import '../data/repositories/storage_repository.dart';
import '../data/repositories/supabase_documents_repository.dart';
import '../data/repositories/supabase_storage_repository.dart';
import '../features/session/session_controller.dart';
import 'connectivity/connectivity_service.dart';
import 'services/location_service.dart';
import 'services/media_picker.dart';

/// تُستبدل في main() بالقيم المقروءة من --dart-define.
final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => throw UnimplementedError(
    'appEnvironmentProvider must be overridden in main()',
  ),
);

/// وضع العرض التجريبي: بيانات محلية في الذاكرة بدل Supabase.
/// يُفعّل تلقائيًا لما إعدادات الخادم مش موجودة، ويرجع لحاله بمجرد ضبطها.
final demoModeProvider = Provider<bool>((ref) => false);

/// عميل Supabase الوحيد في التطبيق. تُستبدل في الاختبارات ببديل محلي.
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) =>
      throw UnimplementedError('supabaseClientProvider must be overridden'),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.auth
      : SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.profiles
      : SupabaseProfileRepository(ref.watch(supabaseClientProvider)),
);

/// عدد الإشعارات غير المقروءة للحساب الحالي — للشارة على جرس الرئيسية.
final unreadNotificationsProvider = FutureProvider.autoDispose<int>((
  ref,
) async {
  final userId = ref.watch(
    sessionProvider.select((value) => value.value?.session?.userId),
  );
  if (userId == null) return 0;
  final items = await ref
      .watch(notificationsRepositoryProvider)
      .fetchForUser(userId);
  return items.where((item) => item.readAt == null).length;
});

final sharedPreferencesProvider = FutureProvider<SharedPreferences>(
  (ref) => SharedPreferences.getInstance(),
);

/// هل شاهد المستخدم شاشة الترحيب؟
/// `null` = لسه بنقرأ من التخزين المحلي، وبعدها true/false.
final welcomeSeenProvider = NotifierProvider<WelcomeSeenController, bool?>(
  WelcomeSeenController.new,
);

class WelcomeSeenController extends Notifier<bool?> {
  static const String storageKey = 'welcome_seen';

  @override
  bool? build() {
    unawaited(_restore());
    return null;
  }

  Future<void> _restore() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    if (!ref.mounted || state != null) return;
    state = prefs.getBool(storageKey) ?? false;
  }

  /// تُسجَّل المشاهدة فورًا في الذاكرة ثم في التخزين، فلا يعود الترحيب يظهر.
  Future<void> markSeen() async {
    state = true;
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(storageKey, true);
  }
}

/// روابط العودة من البريد. في الاختبارات تُستبدل بتدفّق فاضي
/// لأن قناة النظام غير موجودة هناك.
final deepLinkStreamProvider = Provider<Stream<Uri>>((ref) {
  return AppLinks().uriLinkStream.handleError((Object _) {});
});

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => PluginConnectivityService(),
);

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.notifications
      : SupabaseNotificationsRepository(ref.watch(supabaseClientProvider)),
);

final complaintsRepositoryProvider = Provider<ComplaintsRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.complaints
      : SupabaseComplaintsRepository(ref.watch(supabaseClientProvider)),
);

final patientRepositoryProvider = Provider<PatientRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.patient
      : SupabasePatientRepository(ref.watch(supabaseClientProvider)),
);

final bookingsRepositoryProvider = Provider<BookingsRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.bookings
      : SupabaseBookingsRepository(ref.watch(supabaseClientProvider)),
);

final nurseRepositoryProvider = Provider<NurseRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.nurse
      : SupabaseNurseRepository(ref.watch(supabaseClientProvider)),
);

final storageRepositoryProvider = Provider<StorageRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.storage
      : SupabaseStorageRepository(ref.watch(supabaseClientProvider)),
);

final documentsRepositoryProvider = Provider<DocumentsRepository>(
  (ref) => SupabaseDocumentsRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(storageRepositoryProvider),
  ),
);

final publicProfileRepositoryProvider = Provider<PublicProfileRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? const DemoPublicProfileRepository()
      : SupabasePublicProfileRepository(ref.watch(supabaseClientProvider)),
);

final mediaPickerProvider = Provider<MediaPicker>(
  (ref) => ImagePickerMediaPicker(),
);

final institutionRepositoryProvider = Provider<InstitutionRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.institution
      : SupabaseInstitutionRepository(ref.watch(supabaseClientProvider)),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.catalog
      : SupabaseCatalogRepository(ref.watch(supabaseClientProvider)),
);

final matchingRepositoryProvider = Provider<MatchingRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.matching
      : SupabaseMatchingRepository(ref.watch(supabaseClientProvider)),
);

final commissionRepositoryProvider = Provider<CommissionRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.commission
      : SupabaseCommissionRepository(ref.watch(supabaseClientProvider)),
);

final directoryRepositoryProvider = Provider<DirectoryRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.directory
      : SupabaseDirectoryRepository(ref.watch(supabaseClientProvider)),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => GeolocatorLocationService(),
);

final reviewsRepositoryProvider = Provider<ReviewsRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.reviews
      : SupabaseReviewsRepository(ref.watch(supabaseClientProvider)),
);

final adminConsoleRepositoryProvider = Provider<AdminConsoleRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.adminConsole
      : SupabaseAdminConsoleRepository(ref.watch(supabaseClientProvider)),
);

final catalogAdminRepositoryProvider = Provider<CatalogAdminRepository>(
  (ref) => ref.watch(demoModeProvider)
      ? DemoBackend.instance.catalogAdmin
      : SupabaseCatalogAdminRepository(ref.watch(supabaseClientProvider)),
);
