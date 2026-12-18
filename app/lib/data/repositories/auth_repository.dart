import '../models/account.dart';

/// أنواع فشل المصادقة التي يعرضها التطبيق برسائل مترجمة.
enum AuthFailureKind {
  invalidCredentials,
  emailNotConfirmed,
  emailInUse,
  emailInvalid,
  invalidPhone,
  signupDisabled,
  weakPassword,
  rateLimited,
  network,
  serverError,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.kind, {this.detail});

  final AuthFailureKind kind;

  /// نص تقني من الخادم، للسجلات فقط ولا يُعرض للمستخدم.
  final String? detail;

  @override
  String toString() => 'AuthFailure($kind${detail == null ? '' : ': $detail'})';
}

class SignUpOutcome {
  const SignUpOutcome({
    required this.session,
    required this.needsEmailConfirmation,
  });

  final AuthSession? session;
  final bool needsEmailConfirmation;
}

/// واجهة مصادقة مجرّدة: التطبيق يعتمد عليها، والتنفيذ الحقيقي في Supabase.
/// هذا ما يسمح باختبار الشاشات دون شبكة.
abstract class AuthRepository {
  Stream<AuthSession?> authStateChanges();

  Future<AuthSession?> currentSession();

  Future<void> signIn({required String email, required String password});

  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    required String requestedRole,
  });

  Future<void> signOut();

  Future<void> sendPasswordReset(String email);

  /// يحدّث كلمة المرور بعد فتح رابط الاستعادة.
  Future<void> updatePassword(String password);
}
