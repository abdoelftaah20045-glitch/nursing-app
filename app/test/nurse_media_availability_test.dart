import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/availability_rule.dart';
import 'package:nursing_app/data/models/nurse_profile.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_documents_repository.dart';
import 'fakes/fake_media_picker.dart';
import 'fakes/fake_nurse_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'fakes/fake_storage_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'n@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'أحمد',
  phone: null,
  locale: 'ar',
  isActive: true,
);

FakeProfileRepository nurseProfileRepo() => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: const [UserRole.nurse],
  },
);

void main() {
  testWidgets('الممرض يرفع صورة شخصية إلى مخزن خاص ويحفظ مسارها', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(providerId: 'provider-1'),
    );
    final storage = FakeStorageRepository();
    final picker = FakeMediaPicker(media: FakeMediaPicker.sample());

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseProfileRepo(),
      nurse: nurse,
      storage: storage,
      mediaPicker: picker,
    );

    await tester.tap(find.byIcon(Icons.badge_outlined).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.photo_camera_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('من المعرض'));
    await tester.pumpAndSettle();

    expect(picker.pickCount, 1);
    expect(picker.lastFromCamera, isFalse);
    expect(storage.uploads, hasLength(1));
    expect(storage.uploads.single.bucket, 'avatars');
    expect(storage.uploads.single.path, startsWith('$userId/'));
    expect(nurse.avatarPaths, hasLength(1));
    expect(find.text('تم تحديث صورتك'), findsOneWidget);
  });

  testWidgets('رفض اختيار الصورة لا يرفع شيئًا', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final storage = FakeStorageRepository();
    final picker = FakeMediaPicker();

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseProfileRepo(),
      nurse: FakeNurseRepository(
        profile: const NurseProfile(providerId: 'provider-1'),
      ),
      storage: storage,
      mediaPicker: picker,
    );

    await tester.tap(find.byIcon(Icons.badge_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.photo_camera_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('من المعرض'));
    await tester.pumpAndSettle();

    expect(picker.pickCount, 1);
    expect(storage.uploads, isEmpty);
  });

  testWidgets('الممرض يضيف وقت عمل ويحذفه', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(providerId: 'provider-1'),
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseProfileRepo(),
      nurse: nurse,
    );

    await tester.tap(find.byIcon(Icons.badge_outlined).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('أوقات العمل'));
    await tester.pumpAndSettle();

    expect(find.text('لم تحدد أوقات عمل بعد'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'إضافة وقت'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(nurse.availability, hasLength(1));
    expect(nurse.availability.single.startMinutes, 9 * 60);
    expect(nurse.availability.single.endMinutes, 17 * 60);
    expect(find.text('09:00 - 17:00'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(nurse.availability, isEmpty);
    expect(find.text('لم تحدد أوقات عمل بعد'), findsOneWidget);
  });

  testWidgets('الأوقات المحفوظة تظهر بترتيبها', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(providerId: 'provider-1'),
      availability: const [
        AvailabilityRule(
          id: 'rule-1',
          providerId: 'provider-1',
          weekday: 1,
          startMinutes: 8 * 60,
          endMinutes: 14 * 60,
        ),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseProfileRepo(),
      nurse: nurse,
    );

    await tester.tap(find.byIcon(Icons.badge_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('أوقات العمل'));
    await tester.pumpAndSettle();

    expect(find.text('الاثنين'), findsOneWidget);
    expect(find.text('08:00 - 14:00'), findsOneWidget);
  });

  testWidgets('إرفاق صورة الترخيص يرفع مستندًا ويربطه بالمؤهل', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(providerId: 'provider-1'),
    );
    final documents = FakeDocumentsRepository();
    final picker = FakeMediaPicker(media: FakeMediaPicker.sample());

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseProfileRepo(),
      nurse: nurse,
      documents: documents,
      mediaPicker: picker,
    );

    await tester.tap(find.byIcon(Icons.badge_outlined).first);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'إضافة مؤهل'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          )
          .first,
      'ترخيص التمريض',
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'إرفاق صورة المستند'));
    await tester.pumpAndSettle();
    expect(find.text('تم اختيار صورة المستند'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حفظ'),
      ),
    );
    await tester.pumpAndSettle();

    expect(documents.uploads, hasLength(1));
    expect(documents.uploads.single.owner, userId);
    expect(documents.uploads.single.type, 'nursing_license');
    expect(nurse.credentials, hasLength(1));
    expect(nurse.credentials.single.documentId, 'doc-1');
  });
}
