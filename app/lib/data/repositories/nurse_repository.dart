import '../models/nurse_profile.dart';

class NurseFailure implements Exception {
  const NurseFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'NurseFailure(${detail ?? ''})';
}

abstract class NurseRepository {
  /// مقدّم الخدمة المرتبط بحساب الممرض (kind = nurse).
  Future<String?> fetchProviderId(String profileId);

  Future<NurseProfile?> fetchProfile(String providerId);

  Future<void> saveProfile(NurseProfile profile);

  Future<List<NurseCredential>> fetchCredentials(String providerId);

  Future<void> addCredential(NurseCredential credential, {required String providerId});

  Future<List<NurseServiceItem>> fetchServices(String providerId);

  Future<void> setPrice({
    required String providerServiceId,
    required int amountMinor,
    String currency = 'EGP',
    String unit = 'visit',
  });
}
