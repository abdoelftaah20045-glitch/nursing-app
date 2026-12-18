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
import 'config/app_environment.dart';
import '../data/repositories/catalog_admin_repository.dart';
import '../data/repositories/catalog_repository.dart';
import '../data/repositories/reviews_repository.dart';
import '../data/repositories/supabase_reviews_repository.dart';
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
import 'connectivity/connectivity_service.dart';
import 'services/location_service.dart';
import 'services/media_picker.dart';

/// تُستبدل في main() بالقيم المقروءة من --dart-define.
final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => throw UnimplementedError(
    'appEnvironmentProvider must be overridden in main()',
  ),
);

/// عميل Supabase الوحيد في التطبيق. تُستبدل في الاختبارات ببديل محلي.
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) =>
      throw UnimplementedError('supabaseClientProvider must be overridden'),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SupabaseProfileRepository(ref.watch(supabaseClientProvider)),
);

final sharedPreferencesProvider = FutureProvider<SharedPreferences>(
  (ref) => SharedPreferences.getInstance(),
);

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => PluginConnectivityService(),
);

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => SupabaseNotificationsRepository(ref.watch(supabaseClientProvider)),
);

final complaintsRepositoryProvider = Provider<ComplaintsRepository>(
  (ref) => SupabaseComplaintsRepository(ref.watch(supabaseClientProvider)),
);

final patientRepositoryProvider = Provider<PatientRepository>(
  (ref) => SupabasePatientRepository(ref.watch(supabaseClientProvider)),
);

final bookingsRepositoryProvider = Provider<BookingsRepository>(
  (ref) => SupabaseBookingsRepository(ref.watch(supabaseClientProvider)),
);

final nurseRepositoryProvider = Provider<NurseRepository>(
  (ref) => SupabaseNurseRepository(ref.watch(supabaseClientProvider)),
);

final storageRepositoryProvider = Provider<StorageRepository>(
  (ref) => SupabaseStorageRepository(ref.watch(supabaseClientProvider)),
);

final documentsRepositoryProvider = Provider<DocumentsRepository>(
  (ref) => SupabaseDocumentsRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(storageRepositoryProvider),
  ),
);

final mediaPickerProvider = Provider<MediaPicker>(
  (ref) => ImagePickerMediaPicker(),
);

final institutionRepositoryProvider = Provider<InstitutionRepository>(
  (ref) => SupabaseInstitutionRepository(ref.watch(supabaseClientProvider)),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => SupabaseCatalogRepository(ref.watch(supabaseClientProvider)),
);

final matchingRepositoryProvider = Provider<MatchingRepository>(
  (ref) => SupabaseMatchingRepository(ref.watch(supabaseClientProvider)),
);

final commissionRepositoryProvider = Provider<CommissionRepository>(
  (ref) => SupabaseCommissionRepository(ref.watch(supabaseClientProvider)),
);

final directoryRepositoryProvider = Provider<DirectoryRepository>(
  (ref) => SupabaseDirectoryRepository(ref.watch(supabaseClientProvider)),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => GeolocatorLocationService(),
);

final reviewsRepositoryProvider = Provider<ReviewsRepository>(
  (ref) => SupabaseReviewsRepository(ref.watch(supabaseClientProvider)),
);

final catalogAdminRepositoryProvider = Provider<CatalogAdminRepository>(
  (ref) => SupabaseCatalogAdminRepository(ref.watch(supabaseClientProvider)),
);
