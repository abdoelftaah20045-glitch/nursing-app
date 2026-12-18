import 'package:nursing_app/data/models/availability_rule.dart';
import 'package:nursing_app/data/models/nurse_profile.dart';
import 'package:nursing_app/data/models/nurse_service_area.dart';
import 'package:nursing_app/data/repositories/nurse_repository.dart';

class FakeNurseRepository implements NurseRepository {
  FakeNurseRepository({
    this.providerId = 'provider-1',
    this.profile,
    List<NurseCredential>? credentials,
    List<NurseServiceItem>? services,
    List<AvailabilityRule>? availability,
    this.serviceArea,
    this.sharedLocation,
  }) : credentials = credentials ?? <NurseCredential>[],
       services = services ?? <NurseServiceItem>[],
       availability = availability ?? <AvailabilityRule>[];

  final String? providerId;
  NurseProfile? profile;
  final List<NurseCredential> credentials;
  final List<NurseServiceItem> services;
  final List<AvailabilityRule> availability;
  final List<String> avatarPaths = <String>[];
  NurseServiceArea? serviceArea;
  ({double latitude, double longitude, String? city})? sharedLocation;
  int clearLocationCalls = 0;
  bool trackingShared = false;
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

  @override
  Future<void> setAvatarPath({
    required String providerId,
    required String path,
  }) async {
    if (fail) throw const NurseFailure();
    avatarPaths.add(path);
  }

  @override
  Future<List<AvailabilityRule>> fetchAvailability(String providerId) async {
    if (fail) throw const NurseFailure();
    return List<AvailabilityRule>.unmodifiable(availability);
  }

  @override
  Future<AvailabilityRule> addAvailability({
    required String providerId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    String timezone = 'Africa/Cairo',
  }) async {
    if (fail) throw const NurseFailure();
    final rule = AvailabilityRule(
      id: 'rule-${availability.length + 1}',
      providerId: providerId,
      weekday: weekday,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );
    availability.add(rule);
    return rule;
  }

  @override
  Future<void> deleteAvailability(String ruleId) async {
    if (fail) throw const NurseFailure();
    availability.removeWhere((rule) => rule.id == ruleId);
  }

  @override
  Future<NurseServiceArea?> fetchServiceArea(String providerId) async {
    if (fail) throw const NurseFailure();
    return serviceArea;
  }

  @override
  Future<void> saveServiceArea(NurseServiceArea area) async {
    if (fail) throw const NurseFailure();
    serviceArea = area;
  }

  @override
  Future<void> shareLocation({
    required String providerId,
    required double latitude,
    required double longitude,
    String? city,
  }) async {
    if (fail) throw const NurseFailure();
    sharedLocation = (latitude: latitude, longitude: longitude, city: city);
  }

  @override
  Future<void> clearLocation(String providerId) async {
    if (fail) throw const NurseFailure();
    clearLocationCalls += 1;
    sharedLocation = null;
  }

  @override
  Future<bool> isLocationShared(String providerId) async {
    if (fail) throw const NurseFailure();
    return sharedLocation != null;
  }

  @override
  Future<bool> isTrackingShared(String providerId) async {
    if (fail) throw const NurseFailure();
    return trackingShared;
  }

  @override
  Future<void> setTrackingShared({
    required String providerId,
    required bool shared,
  }) async {
    if (fail) throw const NurseFailure();
    trackingShared = shared;
  }
}
