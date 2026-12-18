import '../models/nurse_public_profile.dart';
import '../repositories/public_profile_repository.dart';

class FakePublicProfileRepository implements PublicProfileRepository {
  FakePublicProfileRepository({Map<String, NursePublicProfile>? profiles})
    : profiles = profiles ?? <String, NursePublicProfile>{};

  final Map<String, NursePublicProfile> profiles;
  bool fail = false;

  @override
  Future<NursePublicProfile?> fetch(String providerId) async {
    if (fail) throw const PublicProfileFailure();
    return profiles[providerId];
  }
}
