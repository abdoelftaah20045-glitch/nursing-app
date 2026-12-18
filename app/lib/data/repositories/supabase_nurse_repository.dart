import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/availability_rule.dart';
import '../models/nurse_profile.dart';
import '../models/nurse_service_area.dart';
import 'nurse_repository.dart';

class SupabaseNurseRepository implements NurseRepository {
  SupabaseNurseRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<String?> fetchProviderId(String profileId) async {
    try {
      final row = await _client
          .from('providers')
          .select('id')
          .eq('profile_id', profileId)
          .eq('kind', 'nurse')
          .maybeSingle();
      return row?['id'] as String?;
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<NurseProfile?> fetchProfile(String providerId) async {
    try {
      final row = await _client
          .from('nurse_profiles')
          .select()
          .eq('provider_id', providerId)
          .maybeSingle();
      if (row == null) return null;
      return NurseProfile.fromMap(Map<String, dynamic>.from(row));
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<void> saveProfile(NurseProfile profile) async {
    try {
      await _client.from('nurse_profiles').upsert(profile.toMap());
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<List<NurseCredential>> fetchCredentials(String providerId) async {
    try {
      final rows = await _client
          .from('nurse_credentials')
          .select()
          .eq('provider_id', providerId)
          .order('created_at', ascending: false);
      return rows
          .map((row) => NurseCredential.fromMap(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<void> addCredential(
    NurseCredential credential, {
    required String providerId,
  }) async {
    try {
      await _client
          .from('nurse_credentials')
          .insert(credential.toMap(providerId: providerId));
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<List<NurseServiceItem>> fetchServices(String providerId) async {
    try {
      final rows = await _client
          .from('provider_services')
          .select(
            'id, service_id, approval_status, is_active, service:services(name_ar, name_en), provider_pricing(amount_minor, currency, effective_to)',
          )
          .eq('provider_id', providerId);
      return rows
          .map(
            (row) => NurseServiceItem.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<void> setPrice({
    required String providerServiceId,
    required int amountMinor,
    String currency = 'EGP',
    String unit = 'visit',
  }) async {
    try {
      // السعر القديم يُغلق بتاريخ، فلا يتغيّر سعر أي حجز سابق.
      await _client
          .from('provider_pricing')
          .update({'effective_to': DateTime.now().toUtc().toIso8601String()})
          .eq('provider_service_id', providerServiceId)
          .isFilter('effective_to', null);
      await _client.from('provider_pricing').insert({
        'provider_service_id': providerServiceId,
        'amount_minor': amountMinor,
        'currency': currency,
        'unit': unit,
      });
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<void> setAvatarPath({
    required String providerId,
    required String path,
  }) async {
    try {
      await _client
          .from('nurse_profiles')
          .update({'avatar_path': path})
          .eq('provider_id', providerId);
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<List<AvailabilityRule>> fetchAvailability(String providerId) async {
    try {
      final rows = await _client
          .from('availability_rules')
          .select()
          .eq('provider_id', providerId)
          .order('weekday')
          .order('start_time');
      return rows
          .map(
            (row) => AvailabilityRule.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<AvailabilityRule> addAvailability({
    required String providerId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    String timezone = 'Africa/Cairo',
  }) async {
    try {
      final row = await _client
          .from('availability_rules')
          .insert({
            'provider_id': providerId,
            'weekday': weekday,
            'start_time': AvailabilityRule.timeOf(startMinutes),
            'end_time': AvailabilityRule.timeOf(endMinutes),
            'timezone': timezone,
          })
          .select()
          .single();
      return AvailabilityRule.fromMap(Map<String, dynamic>.from(row));
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<void> deleteAvailability(String ruleId) async {
    try {
      await _client.from('availability_rules').delete().eq('id', ruleId);
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<NurseServiceArea?> fetchServiceArea(String providerId) async {
    try {
      final row = await _client
          .from('nurse_service_areas')
          .select()
          .eq('provider_id', providerId)
          .maybeSingle();
      if (row == null) return null;
      return NurseServiceArea.fromMap(Map<String, dynamic>.from(row));
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<void> saveServiceArea(NurseServiceArea area) async {
    try {
      await _client.from('nurse_service_areas').upsert(area.toMap());
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<void> shareLocation({
    required String providerId,
    required double latitude,
    required double longitude,
    String? city,
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      await _client.from('provider_locations').upsert({
        'provider_id': providerId,
        'latitude': latitude,
        'longitude': longitude,
        'city': city,
        'consent_at': now,
        'shared_at': now,
      });
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<void> clearLocation(String providerId) async {
    try {
      await _client
          .from('provider_locations')
          .delete()
          .eq('provider_id', providerId);
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<bool> isLocationShared(String providerId) async {
    try {
      final row = await _client
          .from('provider_locations')
          .select('provider_id')
          .eq('provider_id', providerId)
          .maybeSingle();
      return row != null;
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<bool> isTrackingShared(String providerId) async {
    try {
      final row = await _client
          .from('providers')
          .select('share_tracking')
          .eq('id', providerId)
          .maybeSingle();
      return (row?['share_tracking'] as bool?) ?? false;
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }

  @override
  Future<void> setTrackingShared({
    required String providerId,
    required bool shared,
  }) async {
    try {
      await _client
          .from('providers')
          .update({'share_tracking': shared})
          .eq('id', providerId);
    } catch (error) {
      throw NurseFailure(detail: error.toString());
    }
  }
}
