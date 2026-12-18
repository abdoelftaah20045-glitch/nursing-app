import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/app.dart';
import 'package:nursing_app/core/config/app_environment.dart';
import 'package:nursing_app/core/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_auth_repository.dart';
import '../fakes/fake_bookings_repository.dart';
import '../fakes/fake_complaints_repository.dart';
import '../fakes/fake_nurse_repository.dart';
import '../fakes/fake_patient_repository.dart';
import '../fakes/fake_notifications_repository.dart';
import '../fakes/fake_connectivity_service.dart';
import '../fakes/fake_catalog_admin_repository.dart';
import '../fakes/fake_catalog_repository.dart';
import '../fakes/fake_commission_repository.dart';
import '../fakes/fake_directory_repository.dart';
import '../fakes/fake_documents_repository.dart';
import '../fakes/fake_institution_repository.dart';
import '../fakes/fake_location_service.dart';
import '../fakes/fake_matching_repository.dart';
import '../fakes/fake_media_picker.dart';
import '../fakes/fake_storage_repository.dart';
import '../fakes/fake_profile_repository.dart';
import '../fakes/fake_reviews_repository.dart';
import 'package:nursing_app/data/demo/fake_public_profile_repository.dart';

const AppEnvironment testEnvironment = AppEnvironment(
  flavor: AppFlavor.development,
  supabaseUrl: 'https://test-project.supabase.co',
  supabaseAnonKey: 'test-anon-key-0123456789abcdef',
);

/// يشغّل التطبيق كاملًا (راوتر + لغات + مظهر) ببدائل محلية بلا شبكة.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  required FakeProfileRepository profiles,
  FakeConnectivityService? connectivity,
  FakeNotificationsRepository? notifications,
  FakeComplaintsRepository? complaints,
  FakePatientRepository? patient,
  FakeBookingsRepository? bookings,
  FakeNurseRepository? nurse,
  FakeStorageRepository? storage,
  FakeDocumentsRepository? documents,
  FakeMediaPicker? mediaPicker,
  FakeInstitutionRepository? institution,
  FakeCatalogRepository? catalog,
  FakeMatchingRepository? matching,
  FakeCommissionRepository? commission,
  FakeDirectoryRepository? directory,
  FakeCatalogAdminRepository? catalogAdmin,
  FakeReviewsRepository? reviews,
  FakePublicProfileRepository? publicProfiles,
  FakeLocationService? location,
  AppEnvironment environment = testEnvironment,
  Map<String, Object> preferences = const <String, Object>{},
}) async {
  // شاشة الترحيب تُعدّ مشاهدة في الاختبارات إلا لو الاختبار قال غير ذلك.
  SharedPreferences.setMockInitialValues({
    'welcome_seen': true,
    ...preferences,
  });

  // مقاس هاتف حقيقي بدل 800x600 الافتراضي، فتُبنى الشاشات الطويلة كاملة.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appEnvironmentProvider.overrideWithValue(environment),
        // لا قناة روابط نظام في الاختبارات.
        deepLinkStreamProvider.overrideWithValue(const Stream<Uri>.empty()),
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
        connectivityServiceProvider.overrideWithValue(
          connectivity ?? FakeConnectivityService(),
        ),
        notificationsRepositoryProvider.overrideWithValue(
          notifications ?? FakeNotificationsRepository(),
        ),
        complaintsRepositoryProvider.overrideWithValue(
          complaints ?? FakeComplaintsRepository(),
        ),
        patientRepositoryProvider.overrideWithValue(
          patient ?? FakePatientRepository(),
        ),
        bookingsRepositoryProvider.overrideWithValue(
          bookings ?? FakeBookingsRepository(),
        ),
        nurseRepositoryProvider.overrideWithValue(
          nurse ?? FakeNurseRepository(),
        ),
        storageRepositoryProvider.overrideWithValue(
          storage ?? FakeStorageRepository(),
        ),
        documentsRepositoryProvider.overrideWithValue(
          documents ?? FakeDocumentsRepository(),
        ),
        mediaPickerProvider.overrideWithValue(mediaPicker ?? FakeMediaPicker()),
        institutionRepositoryProvider.overrideWithValue(
          institution ?? FakeInstitutionRepository(),
        ),
        catalogRepositoryProvider.overrideWithValue(
          catalog ?? FakeCatalogRepository(),
        ),
        matchingRepositoryProvider.overrideWithValue(
          matching ?? FakeMatchingRepository(),
        ),
        commissionRepositoryProvider.overrideWithValue(
          commission ?? FakeCommissionRepository(),
        ),
        directoryRepositoryProvider.overrideWithValue(
          directory ?? FakeDirectoryRepository(),
        ),
        publicProfileRepositoryProvider.overrideWithValue(
          publicProfiles ?? FakePublicProfileRepository(),
        ),
        reviewsRepositoryProvider.overrideWithValue(
          reviews ?? FakeReviewsRepository(),
        ),
        catalogAdminRepositoryProvider.overrideWithValue(
          catalogAdmin ?? FakeCatalogAdminRepository(),
        ),
        locationServiceProvider.overrideWithValue(
          location ?? FakeLocationService(),
        ),
      ],
      child: const NursingApp(),
    ),
  );
  await tester.pumpAndSettle();
}
