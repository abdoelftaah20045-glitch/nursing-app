import '../models/profile.dart';
import '../models/user_role.dart';

enum ProfileFailureKind { network, notFound, unknown }

class ProfileFailure implements Exception {
  const ProfileFailure(this.kind, {this.detail});

  final ProfileFailureKind kind;
  final String? detail;

  @override
  String toString() =>
      'ProfileFailure($kind${detail == null ? '' : ': $detail'})';
}

abstract class ProfileRepository {
  Future<Profile?> fetchProfile(String userId);

  Future<List<UserRole>> fetchRoles(String userId);

  Future<void> updateProfile({
    required String userId,
    String? fullName,
    String? phone,
    String? locale,
  });
}
