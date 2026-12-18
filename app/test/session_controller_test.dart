import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/core/providers.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';
import 'package:nursing_app/data/repositories/profile_repository.dart';
import 'package:nursing_app/features/session/session_controller.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_profile_repository.dart';

const String userId = 'user-1';

Profile profile({String name = 'مريم'}) => Profile(
  id: userId,
  fullName: name,
  phone: '+201000000000',
  locale: 'ar',
  isActive: true,
);

void main() {
  late FakeAuthRepository auth;
  late FakeProfileRepository profiles;
  late ProviderContainer container;

  setUp(() {
    auth = FakeAuthRepository();
    profiles = FakeProfileRepository();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
      ],
    );
  });

  tearDown(() {
    container.dispose();
    auth.dispose();
  });

  /// Riverpod 3 يجعل المزوّدات auto-dispose: يجب إبقاء مستمع قبل قراءة المستقبل.
  Future<AccountState> readState() async {
    final subscription = container.listen(sessionProvider, (_, _) {});
    addTearDown(subscription.close);
    await pumpEventQueue();
    return container.read(sessionProvider.future);
  }

  test('زائر بلا جلسة', () async {
    final state = await readState();
    expect(state.isSignedIn, isFalse);
    expect(state.primaryRole, isNull);
  });

  test('مريض مسجّل يظهر بدوره واسمه', () async {
    profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.patient],
      },
    );
    container.dispose();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
      ],
    );
    auth.emit(const AuthSession(userId: userId, email: 'p@example.com'));

    await pumpEventQueue();
    final state = await readState();
    expect(state.isSignedIn, isTrue);
    expect(state.primaryRole, UserRole.patient);
    expect(state.displayName, 'مريم');
  });

  test('صاحب دورين يظهر بالدور الأعلى', () async {
    profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.patient, UserRole.agencyStaff],
      },
    );
    container.dispose();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
      ],
    );
    auth.emit(const AuthSession(userId: userId));

    final state = await readState();
    expect(state.primaryRole, UserRole.agencyStaff);
  });

  test('حساب بلا دور لا يكون جاهزًا', () async {
    profiles = FakeProfileRepository(profiles: {userId: profile()});
    container.dispose();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
      ],
    );
    auth.emit(const AuthSession(userId: userId));

    await pumpEventQueue();
    final state = await readState();
    expect(state.isSignedIn, isTrue);
    expect(state.isReady, isFalse);
    expect(state.primaryRole, isNull);
  });

  test('فشل قراءة الملف الشخصي يصل كخطأ', () async {
    profiles = FakeProfileRepository()..failWithNetwork = true;
    container.dispose();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
      ],
    );
    auth.emit(const AuthSession(userId: userId));

    final subscription = container.listen(sessionProvider, (_, _) {});
    addTearDown(subscription.close);
    await pumpEventQueue();
    final value = container.read(sessionProvider);
    expect(value.hasError, isTrue);
    expect(value.error, isA<ProfileFailure>());
  });
}
