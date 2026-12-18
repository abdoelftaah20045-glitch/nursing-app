import 'dart:async';

import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/repositories/auth_repository.dart';

/// بديل Supabase في الاختبارات: يتحكم فيه الاختبار بالكامل، بلا شبكة.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthSession? initialSession}) : _current = initialSession;

  final StreamController<AuthSession?> _controller =
      StreamController<AuthSession?>.broadcast();
  AuthSession? _current;

  /// ما أرسله التطبيق فعليًا عند التسجيل.
  Map<String, String>? lastSignUp;
  String? lastResetEmail;
  int signOutCount = 0;

  /// عند true يرمي تسجيل الدخول خطأ اعتماد.
  bool failSignIn = false;

  /// عند false يعيد التسجيل "بانتظار تأكيد البريد".
  bool autoConfirmSignUp = true;

  @override
  Stream<AuthSession?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AuthSession?> currentSession() async => _current;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (failSignIn) {
      throw const AuthFailure(AuthFailureKind.invalidCredentials);
    }
    emit(AuthSession(userId: 'user-1', email: email));
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    required String requestedRole,
  }) async {
    lastSignUp = {
      'email': email,
      'fullName': fullName,
      'phone': phone ?? '',
      'requestedRole': requestedRole,
    };
    final session = autoConfirmSignUp
        ? AuthSession(userId: 'user-1', email: email)
        : null;
    if (session != null) emit(session);
    return SignUpOutcome(
      session: session,
      needsEmailConfirmation: session == null,
    );
  }

  @override
  Future<void> signOut() async {
    signOutCount++;
    emit(null);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    lastResetEmail = email;
  }

  /// آخر كلمة مرور حُدّثت من رابط الاستعادة (للاختبار).
  String? lastUpdatedPassword;

  @override
  Future<void> updatePassword(String password) async {
    lastUpdatedPassword = password;
  }

  void emit(AuthSession? session) {
    _current = session;
    if (!_controller.isClosed) _controller.add(session);
  }

  Future<void> dispose() => _controller.close();
}
