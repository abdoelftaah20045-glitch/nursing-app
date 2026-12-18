import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/patient_address.dart';
import '../models/patient_profile.dart';
import 'patient_repository.dart';

class SupabasePatientRepository implements PatientRepository {
  SupabasePatientRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<PatientProfile?> fetchMedicalProfile(String profileId) async {
    try {
      final row = await _client
          .from('patient_profiles')
          .select()
          .eq('profile_id', profileId)
          .maybeSingle();
      if (row == null) return null;
      return PatientProfile.fromMap(Map<String, dynamic>.from(row));
    } catch (error) {
      throw PatientFailure(detail: error.toString());
    }
  }

  @override
  Future<void> saveMedicalProfile(PatientProfile profile) async {
    try {
      await _client.from('patient_profiles').upsert(profile.toMap());
    } catch (error) {
      throw PatientFailure(detail: error.toString());
    }
  }

  @override
  Future<List<PatientAddress>> fetchAddresses(String patientId) async {
    try {
      final rows = await _client
          .from('patient_addresses')
          .select()
          .eq('patient_id', patientId)
          .order('is_default', ascending: false);
      return rows
          .map((row) => PatientAddress.fromMap(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } catch (error) {
      throw PatientFailure(detail: error.toString());
    }
  }

  @override
  Future<void> saveAddress(
    PatientAddress address, {
    required String patientId,
  }) async {
    try {
      final payload = address.toMap(patientId: patientId);
      if (address.id.isEmpty) {
        await _client.from('patient_addresses').insert(payload);
      } else {
        await _client
            .from('patient_addresses')
            .update(payload)
            .eq('id', address.id);
      }
    } catch (error) {
      throw PatientFailure(detail: error.toString());
    }
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    try {
      await _client.from('patient_addresses').delete().eq('id', addressId);
    } catch (error) {
      throw PatientFailure(detail: error.toString());
    }
  }
}
