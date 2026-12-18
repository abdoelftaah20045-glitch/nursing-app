import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models/account.dart';

/// الجلسة الخام من Supabase Auth (تُصدر القيمة الحالية أولًا ثم كل تغيير).
final authSessionProvider = StreamProvider<AuthSession?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// حالة الحساب: الجلسة + الملف الشخصي + الأدوار.
/// تُعاد بناؤها تلقائيًا كلما تغيّرت الجلسة (دخول/خروج).
final sessionProvider = AsyncNotifierProvider<SessionController, AccountState>(
  SessionController.new,
);

class SessionController extends AsyncNotifier<AccountState> {
  @override
  Future<AccountState> build() async {
    final session = await ref.watch(authSessionProvider.future);
    if (session == null) return const AccountState.signedOut();

    final profiles = ref.watch(profileRepositoryProvider);
    final profile = await profiles.fetchProfile(session.userId);
    final roles = await profiles.fetchRoles(session.userId);

    return AccountState(session: session, profile: profile, roles: roles);
  }

  /// إعادة قراءة البيانات بعد تعديل الملف الشخصي.
  void refresh() => ref.invalidateSelf();
}
