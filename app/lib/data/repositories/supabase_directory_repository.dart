import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/institution_directory.dart';
import 'directory_repository.dart';

class SupabaseDirectoryRepository implements DirectoryRepository {
  SupabaseDirectoryRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<List<DirectoryInstitution>> list({String? search}) async {
    try {
      final rows = await _client.rpc(
        'list_institutions',
        params: {'p_search': search, 'p_type': null, 'p_limit': 50},
      );
      return (rows as List)
          .map(
            (row) => DirectoryInstitution.fromMap(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList(growable: false);
    } catch (error) {
      throw DirectoryFailure(detail: error.toString());
    }
  }

  @override
  Future<void> createServiceRequest({
    required String institutionId,
    String? serviceId,
    String? notes,
    DateTime? preferredAt,
    String? addressLine,
  }) async {
    try {
      await _client.from('institution_service_requests').insert({
        'institution_id': institutionId,
        'patient_profile_id': _client.auth.currentUser?.id,
        'service_id': serviceId,
        'notes': notes?.trim(),
        'preferred_at': preferredAt?.toUtc().toIso8601String(),
        'address_line': addressLine?.trim(),
      });
    } catch (error) {
      throw DirectoryFailure(detail: error.toString());
    }
  }

  @override
  Future<List<PatientServiceRequest>> fetchMyRequests() async {
    try {
      final rows = await _client
          .from('institution_service_requests')
          .select(
            'id, status, created_at, notes, institution:institutions(name), '
            'service:services(name_ar)',
          )
          .order('created_at', ascending: false);
      return rows
          .map(
            (row) =>
                PatientServiceRequest.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw DirectoryFailure(detail: error.toString());
    }
  }
}
