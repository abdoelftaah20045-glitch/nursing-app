import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/admin_console.dart';
import 'admin_console_repository.dart';

class SupabaseAdminConsoleRepository implements AdminConsoleRepository {
  SupabaseAdminConsoleRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<AdminOverview> fetchOverview() async {
    try {
      final row = await _client.from('admin_platform_stats').select().single();
      return AdminOverview.fromMap(Map<String, dynamic>.from(row));
    } catch (error) {
      throw AdminConsoleFailure(detail: error.toString());
    }
  }

  @override
  Future<List<AdminPendingDocument>> fetchPendingDocuments() async {
    try {
      final rows = await _client
          .from('documents')
          .select(
            'id, document_type, created_at, status, owner:profiles!inner(full_name)',
          )
          .eq('status', 'pending')
          .order('created_at')
          .limit(100);
      return rows
          .map(
            (row) => AdminPendingDocument.fromMap(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList(growable: false);
    } catch (error) {
      throw AdminConsoleFailure(detail: error.toString());
    }
  }

  @override
  Future<List<AdminProviderRow>> fetchProviders({String? status}) async {
    try {
      var query = _client
          .from('providers')
          .select('id, display_name, kind, status');
      if (status != null) {
        query = query.eq('status', status);
      }
      final rows = await query.order('display_name').limit(200);
      return rows
          .map(
            (row) =>
                AdminProviderRow.fromMap(Map<String, dynamic>.from(row as Map)),
          )
          .toList(growable: false);
    } catch (error) {
      throw AdminConsoleFailure(detail: error.toString());
    }
  }

  @override
  Future<void> reviewDocument({
    required String documentId,
    required String decision,
    String? note,
  }) async {
    try {
      await _client.rpc(
        'admin_review_document',
        params: {
          'p_document_id': documentId,
          'p_decision': decision,
          'p_note': note,
        },
      );
    } catch (error) {
      throw AdminConsoleFailure(detail: error.toString());
    }
  }

  @override
  Future<void> setProviderStatus({
    required String providerId,
    required String status,
    String? reason,
  }) async {
    try {
      await _client.rpc(
        'admin_set_provider_status',
        params: {
          'p_provider_id': providerId,
          'p_status': status,
          'p_reason': reason,
        },
      );
    } catch (error) {
      throw AdminConsoleFailure(detail: error.toString());
    }
  }

  @override
  Future<List<AdminInstitutionRow>> fetchInstitutions({String? status}) async {
    try {
      var query = _client
          .from('institutions')
          .select('id, name_ar, type, status');
      if (status != null) {
        query = query.eq('status', status);
      }
      final rows = await query.order('created_at').limit(200);
      return rows
          .map(
            (row) => AdminInstitutionRow.fromMap(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList(growable: false);
    } catch (error) {
      throw AdminConsoleFailure(detail: error.toString());
    }
  }

  @override
  Future<List<AdminTicketRow>> fetchTickets({String? status}) async {
    try {
      var query = _client
          .from('support_tickets')
          .select(
            'id, subject, category, status, created_at, opened_by_profile:profiles!support_tickets_opened_by_fkey(full_name)',
          );
      if (status != null) {
        query = query.eq('status', status);
      }
      final rows = await query.order('created_at', ascending: false).limit(200);
      return rows
          .map(
            (row) =>
                AdminTicketRow.fromMap(Map<String, dynamic>.from(row as Map)),
          )
          .toList(growable: false);
    } catch (error) {
      throw AdminConsoleFailure(detail: error.toString());
    }
  }

  @override
  Future<void> replyToTicket({
    required String ticketId,
    required String body,
    bool internal = false,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw const AdminConsoleFailure(detail: 'no session');
      }
      await _client.from('support_ticket_messages').insert({
        'ticket_id': ticketId,
        'author_profile_id': userId,
        'body': body,
        'is_internal': internal,
      });
    } catch (error) {
      if (error is AdminConsoleFailure) rethrow;
      throw AdminConsoleFailure(detail: error.toString());
    }
  }

  @override
  Future<void> updateTicket({
    required String ticketId,
    required String status,
  }) async {
    try {
      await _client.rpc(
        'admin_update_ticket',
        params: {'p_ticket_id': ticketId, 'p_status': status},
      );
    } catch (error) {
      throw AdminConsoleFailure(detail: error.toString());
    }
  }

  @override
  Future<void> setInstitutionStatus({
    required String institutionId,
    required String status,
    String? reason,
  }) async {
    try {
      await _client.rpc(
        'admin_set_institution_status',
        params: {
          'p_institution_id': institutionId,
          'p_status': status,
          'p_reason': reason,
        },
      );
    } catch (error) {
      throw AdminConsoleFailure(detail: error.toString());
    }
  }
}
