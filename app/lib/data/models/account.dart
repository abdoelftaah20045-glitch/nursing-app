import 'profile.dart';
import 'user_role.dart';

/// جلسة المصادقة كما يحتاجها التطبيق: معرّف المستخدم وبريده.
class AuthSession {
  const AuthSession({required this.userId, this.email});

  final String userId;
  final String? email;
}

/// حالة الحساب الكاملة: الجلسة + الملف الشخصي + الأدوار.
class AccountState {
  const AccountState({
    this.session,
    this.profile,
    this.roles = const <UserRole>[],
  });

  const AccountState.signedOut()
    : session = null,
      profile = null,
      roles = const <UserRole>[];

  final AuthSession? session;
  final Profile? profile;
  final List<UserRole> roles;

  bool get isSignedIn => session != null;

  /// الدور الذي تحكم عليه الشاشة الرئيسية.
  UserRole? get primaryRole => UserRole.highest(roles);

  /// هل الحساب جاهز للاستخدام (مسجّل، وله دور معروف)؟
  bool get isReady => isSignedIn && primaryRole != null;

  /// حساب أوقفته الإدارة: لا وصول لأي شاشة داخلية.
  bool get isBlocked => profile != null && !profile!.isActive;

  /// يحتاج استكمال الاسم قبل استخدام التطبيق.
  bool get needsProfileCompletion =>
      profile != null && profile!.fullName.trim().isEmpty;

  String get displayName {
    final name = profile?.fullName.trim() ?? '';
    return name.isEmpty ? (session?.email ?? '') : name;
  }

  AccountState copyWith({Profile? profile, List<UserRole>? roles}) =>
      AccountState(
        session: session,
        profile: profile ?? this.profile,
        roles: roles ?? this.roles,
      );
}
