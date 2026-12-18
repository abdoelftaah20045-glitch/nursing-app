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
  Future<List<AdminDailyRevenue>> fetchDailyRevenue() async {
    try {
      final rows = await _client
          .from('admin_daily_bookings')
          .select()
          .order('day', ascending: false);
      return rows
          .map(
            (row) => AdminDailyRevenue.fromMap(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList(growable: false);
    } catch (error) {
      throw AdminConsoleFailure(detail: error.toString());
    }
  }

  @override
  Future<List<AdminBookingRow>> fetchBookings({String? status}) async {
    try {
      var query = _client
          .from('bookings')
          .select('id, status, scheduled_start, patient_id, provider_id');
      if (status != null) {
        query = query.eq('status', status);
      }
      final rows = await query
          .order('scheduled_start', ascending: false)
          .limit(100);
      final bookings = rows
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList(growable: false);
      if (bookings.isEmpty) return const <AdminBookingRow>[];

      final ids = bookings.map((b) => b['id'] as String).toList();
      final patientIds = bookings
          .map((b) => b['patient_id'] as String?)
          .whereType<String>()
          .toSet()
          .toList();
      final providerIds = bookings
          .map((b) => b['provider_id'] as String?)
          .whereType<String>()
          .toSet()
          .toList();

      // استعلامان منفصلان بدل الاعتماد على أسماء قيود خارجية.
      final patients = patientIds.isEmpty
          ? const <Map<String, dynamic>>[]
          : (await _client
                    .from('profiles')
                    .select('id, full_name')
                    .inFilter('id', patientIds))
                .map((row) => Map<String, dynamic>.from(row as Map))
                .toList(growable: false);
      final providers = providerIds.isEmpty
          ? const <Map<String, dynamic>>[]
          : (await _client
                    .from('providers')
                    .select('id, display_name')
                    .inFilter('id', providerIds))
                .map((row) => Map<String, dynamic>.from(row as Map))
                .toList(growable: false);
      final financials = await _client
          .from('booking_financials')
          .select('booking_id, total_minor')
          .inFilter('booking_id', ids);

      final patientNames = {
        for (final p in patients) p['id'] as String: p['full_name'] as String?,
      };
      final providerNames = {
        for (final p in providers)
          p['id'] as String: p['display_name'] as String?,
      };
      final totals = {
        for (final f in financials)
          (f as Map)['booking_id'] as String:
              (f['total_minor'] as num?)?.toInt() ?? 0,
      };

      return bookings
          .map(
            (b) => AdminBookingRow.fromMap(
              b,
              patientName: patientNames[b['patient_id']] ?? '—',
              providerName: providerNames[b['provider_id']] ?? '—',
              totalMinor: totals[b['id']] ?? 0,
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
