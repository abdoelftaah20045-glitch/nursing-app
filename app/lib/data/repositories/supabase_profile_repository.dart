import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/profile.dart';
import '../models/user_role.dart';
import 'profile_repository.dart';

/// قراءة وتحديث الملف الشخصي والأدوار من قاعدة البيانات.
/// الصلاحيات محفوظة في RLS: المستخدم يرى ملفه فقط (وأطراف حجوزاته).
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<Profile?> fetchProfile(String userId) async {
    try {
      final row = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return null;
      return Profile.fromMap(Map<String, dynamic>.from(row));
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<List<UserRole>> fetchRoles(String userId) async {
    try {
      final rows = await _client
          .from('user_roles')
          .select('role')
          .eq('profile_id', userId);
      final roles = <UserRole>[];
      for (final row in rows) {
        final role = UserRole.fromDb(
          Map<String, dynamic>.from(row)['role'] as String?,
        );
        if (role != null && !roles.contains(role)) roles.add(role);
      }
      return roles;
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> updateProfile({
    required String userId,
    String? fullName,
    String? phone,
    String? locale,
  }) async {
    final changes = <String, dynamic>{};
    if (fullName != null) {
      changes['full_name'] = fullName.trim();
    }
    if (phone != null) {
      changes['phone'] = phone.trim().isEmpty ? null : phone.trim();
    }
    if (locale != null) {
      changes['locale'] = locale;
    }
    if (changes.isEmpty) {
      return;
    }
    try {
      await _client.from('profiles').update(changes).eq('id', userId);
    } catch (error) {
      throw _failure(error);
    }
  }

  ProfileFailure _failure(Object error) {
    if (error is SocketException || error is sb.AuthRetryableFetchException) {
      return ProfileFailure(
        ProfileFailureKind.network,
        detail: error.toString(),
      );
    }
    return ProfileFailure(ProfileFailureKind.unknown, detail: error.toString());
  }
}
