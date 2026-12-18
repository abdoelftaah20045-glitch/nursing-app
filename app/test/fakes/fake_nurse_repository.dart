import 'package:nursing_app/data/models/nurse_profile.dart';
import 'package:nursing_app/data/repositories/nurse_repository.dart';

class FakeNurseRepository implements NurseRepository {
  FakeNurseRepository({
    this.providerId = 'provider-1',
    this.profile,
    List<NurseCredential>? credentials,
    List<NurseServiceItem>? services,
  }) : credentials = credentials ?? <NurseCredential>[],
       services = services ?? <NurseServiceItem>[];

  final String? providerId;
  NurseProfile? profile;
  final List<NurseCredential> credentials;
  final List<NurseServiceItem> services;
  NurseProfile? lastSaved;
  int priceUpdates = 0;
  bool fail = false;

  @override
  Future<String?> fetchProviderId(String profileId) async {
    if (fail) throw const NurseFailure();
    return providerId;
  }

  @override
  Future<NurseProfile?> fetchProfile(String providerId) async {
    if (fail) throw const NurseFailure();
    return profile;
  }

  @override
  Future<void> saveProfile(NurseProfile value) async {
    if (fail) throw const NurseFailure();
    profile = value;
    lastSaved = value;
  }

  @override
  Future<List<NurseCredential>> fetchCredentials(String providerId) async {
    if (fail) throw const NurseFailure();
    return List<NurseCredential>.unmodifiable(credentials);
  }

  @override
  Future<void> addCredential(
    NurseCredential credential, {
    required String providerId,
  }) async {
    if (fail) throw const NurseFailure();
    credentials.add(credential);
  }

  @override
  Future<List<NurseServiceItem>> fetchServices(String providerId) async {
    if (fail) throw const NurseFailure();
    return List<NurseServiceItem>.unmodifiable(services);
  }

  @override
  Future<void> setPrice({
    required String providerServiceId,
    required int amountMinor,
    String currency = 'EGP',
    String unit = 'visit',
  }) async {
    if (fail) throw const NurseFailure();
    priceUpdates++;
  }
}
