import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/account.dart';
import 'auth_repository.dart';

/// رابط العودة الموحّد من رسائل البريد (مُسجّل في AndroidManifest وInfo.plist).
const String authCallbackUrl = 'nursing://auth-callback';

/// تنفيذ المصادقة على Supabase Auth (بريد + كلمة مرور).
/// رقم الهاتف لا يُستخدم لتسجيل الدخول؛ يُرسل كبيان في الملف الشخصي فقط.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Stream<AuthSession?> authStateChanges() async* {
    yield _map(_client.auth.currentSession);
    yield* _client.auth.onAuthStateChange.map((state) => _map(state.session));
  }

  @override
  Future<AuthSession?> currentSession() async =>
      _map(_client.auth.currentSession);

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    required String requestedRole,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: authCallbackUrl,
        data: <String, dynamic>{
          'full_name': fullName.trim(),
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          'requested_role': requestedRole,
        },
      );
      final session = _map(response.session);
      return SignUpOutcome(
        session: session,
        needsEmailConfirmation: session == null,
      );
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: authCallbackUrl,
      );
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> updatePassword(String password) async {
    try {
      await _client.auth.updateUser(sb.UserAttributes(password: password));
    } catch (error) {
      throw _failure(error);
    }
  }

  AuthSession? _map(sb.Session? session) {
    if (session == null) return null;
    return AuthSession(userId: session.user.id, email: session.user.email);
  }

  AuthFailure _failure(Object error) {
    if (error is sb.AuthException) {
      final code = error.code ?? '';
      final message = error.message.toLowerCase();
      final kind = switch (code) {
        'invalid_credentials' ||
        'invalid_grant' => AuthFailureKind.invalidCredentials,
        'email_not_confirmed' => AuthFailureKind.emailNotConfirmed,
        'user_already_exists' || 'email_exists' => AuthFailureKind.emailInUse,
        'weak_password' => AuthFailureKind.weakPassword,
        'email_address_invalid' ||
        'validation_failed' => AuthFailureKind.emailInvalid,
        'phone_exists' || 'invalid_phone' => AuthFailureKind.invalidPhone,
        'signup_disabled' ||
        'email_provider_disabled' => AuthFailureKind.signupDisabled,
        'over_email_send_rate_limit' ||
        'over_request_rate_limit' => AuthFailureKind.rateLimited,
        _ when message.contains('rate limit') => AuthFailureKind.rateLimited,
        _ when message.contains('invalid login credentials') =>
          AuthFailureKind.invalidCredentials,
        _ when message.contains('already registered') =>
          AuthFailureKind.emailInUse,
        _ => AuthFailureKind.unknown,
      };
      return AuthFailure(kind, detail: '${error.code ?? ''} ${error.message}');
    }
    if (error is sb.PostgrestException) {
      final kind = switch (error.code) {
        '23505' => AuthFailureKind.emailInUse,
        '23514' => AuthFailureKind.invalidPhone,
        _ => AuthFailureKind.serverError,
      };
      return AuthFailure(kind, detail: '${error.code} ${error.message}');
    }
    if (error is sb.AuthRetryableFetchException || error is SocketException) {
      return AuthFailure(AuthFailureKind.network, detail: error.toString());
    }
    return AuthFailure(AuthFailureKind.unknown, detail: error.toString());
  }
}
