import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/app.dart';
import 'package:nursing_app/core/config/app_environment.dart';
import 'package:nursing_app/core/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_auth_repository.dart';
import '../fakes/fake_complaints_repository.dart';
import '../fakes/fake_notifications_repository.dart';
import '../fakes/fake_connectivity_service.dart';
import '../fakes/fake_profile_repository.dart';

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
  AppEnvironment environment = testEnvironment,
  Map<String, Object> preferences = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(preferences);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appEnvironmentProvider.overrideWithValue(environment),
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
      ],
      child: const NursingApp(),
    ),
  );
  await tester.pumpAndSettle();
}
