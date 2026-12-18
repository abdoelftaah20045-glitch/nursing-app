import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';
import 'package:nursing_app/data/repositories/profile_repository.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({
    Map<String, Profile>? profiles,
    Map<String, List<UserRole>>? roles,
  }) : _profiles = profiles ?? <String, Profile>{},
       _roles = roles ?? <String, List<UserRole>>{};

  final Map<String, Profile> _profiles;
  final Map<String, List<UserRole>> _roles;

  /// عند true يرمي كل استدعاء خطأ شبكة.
  bool failWithNetwork = false;

  Map<String, String?>? lastUpdate;
  int fetchCount = 0;

  @override
  Future<Profile?> fetchProfile(String userId) async {
    fetchCount++;
    if (failWithNetwork) {
      throw const ProfileFailure(ProfileFailureKind.network);
    }
    return _profiles[userId];
  }

  @override
  Future<List<UserRole>> fetchRoles(String userId) async {
    if (failWithNetwork) {
      throw const ProfileFailure(ProfileFailureKind.network);
    }
    return _roles[userId] ?? const <UserRole>[];
  }

  @override
  Future<void> updateProfile({
    required String userId,
    String? fullName,
    String? phone,
    String? locale,
  }) async {
    if (failWithNetwork) {
      throw const ProfileFailure(ProfileFailureKind.network);
    }
    lastUpdate = {'fullName': fullName, 'phone': phone, 'locale': locale};
    final existing = _profiles[userId];
    if (existing != null) {
      _profiles[userId] = existing.copyWith(
        fullName: fullName,
        phone: phone,
        locale: locale,
      );
    }
  }
}
