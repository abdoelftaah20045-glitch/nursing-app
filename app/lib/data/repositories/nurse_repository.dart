import '../models/availability_rule.dart';
import '../models/nurse_profile.dart';
import '../models/nurse_service_area.dart';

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

  Future<void> addCredential(
    NurseCredential credential, {
    required String providerId,
  });

  Future<List<NurseServiceItem>> fetchServices(String providerId);

  Future<void> setPrice({
    required String providerServiceId,
    required int amountMinor,
    String currency = 'EGP',
    String unit = 'visit',
  });

  /// يحفظ مسار الصورة الشخصية في مخزن avatars.
  Future<void> setAvatarPath({
    required String providerId,
    required String path,
  });

  Future<List<AvailabilityRule>> fetchAvailability(String providerId);

  Future<AvailabilityRule> addAvailability({
    required String providerId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    String timezone = 'Africa/Cairo',
  });

  Future<void> deleteAvailability(String ruleId);

  /// منطقة عمل الممرض (محافظة/مدينة/أحياء).
  Future<NurseServiceArea?> fetchServiceArea(String providerId);

  Future<void> saveServiceArea(NurseServiceArea area);

  /// مشاركة الموقع الحالي بموافقة صريحة؛ لا يُقرأ إلا من صاحبه ويُستخدم للمسافة فقط.
  Future<void> shareLocation({
    required String providerId,
    required double latitude,
    required double longitude,
    String? city,
  });

  /// إيقاف المشاركة وحذف الإحداثيات.
  Future<void> clearLocation(String providerId);

  /// هل الممرض يشارك موقعه الآن؟
  Future<bool> isLocationShared(String providerId);

  /// مشاركة نقاط التتبع أثناء الحجز (مطفأة افتراضيًا).
  Future<bool> isTrackingShared(String providerId);

  Future<void> setTrackingShared({
    required String providerId,
    required bool shared,
  });
}
