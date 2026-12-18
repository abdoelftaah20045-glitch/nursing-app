import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/booking_summary.dart';
import '../models/institution.dart';
import 'institution_repository.dart';

class SupabaseInstitutionRepository implements InstitutionRepository {
  SupabaseInstitutionRepository(this._client);

  final sb.SupabaseClient _client;

  InstitutionFailure _failure(Object error) {
    // أكواد SQLSTATE التي ترفعها دوال قاعدة البيانات، بلا نصوص عربية في الكود.
    if (error is sb.PostgrestException) {
      return switch (error.code) {
        'P0002' => const InstitutionFailure(kind: 'email_unknown'),
        '23514' => const InstitutionFailure(kind: 'last_staff'),
        '42501' => const InstitutionFailure(kind: 'forbidden'),
        '23505' => const InstitutionFailure(kind: 'duplicate'),
        _ => InstitutionFailure(detail: error.message),
      };
    }
    return InstitutionFailure(detail: error.toString());
  }

  @override
  Future<String> register({
    required String name,
    required String type,
    String? contactEmail,
    String? contactPhone,
    String? addressLine,
    String? city,
  }) async {
    try {
      final id = await _client.rpc(
        'register_institution',
        params: {
          'p_name': name.trim(),
          'p_type': type,
          'p_contact_email': contactEmail?.trim(),
          'p_contact_phone': contactPhone?.trim(),
          'p_address_line': addressLine?.trim(),
          'p_city': city?.trim(),
        },
      );
      return id as String;
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<Institution?> fetchMine(String profileId) async {
    try {
      final roles = await _client
          .from('user_roles')
          .select('institution_id')
          .eq('profile_id', profileId)
          .not('institution_id', 'is', null)
          .limit(1);
      if (roles.isEmpty) return null;
      final institutionId = roles.first['institution_id'] as String?;
      if (institutionId == null) return null;
      final row = await _client
          .from('institutions')
          .select()
          .eq('id', institutionId)
          .maybeSingle();
      if (row == null) return null;
      return Institution.fromMap(Map<String, dynamic>.from(row));
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> updateProfile({
    required String institutionId,
    required String name,
    String? contactEmail,
    String? contactPhone,
    String? addressLine,
    String? city,
  }) async {
    try {
      await _client
          .from('institutions')
          .update({
            'name': name.trim(),
            'contact_email': contactEmail?.trim(),
            'contact_phone': contactPhone?.trim(),
            'address_line': addressLine?.trim(),
            'city': city?.trim(),
          })
          .eq('id', institutionId);
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<List<InstitutionBranch>> fetchBranches(String institutionId) async {
    try {
      final rows = await _client
          .from('institution_branches')
          .select()
          .eq('institution_id', institutionId)
          .order('name');
      return rows
          .map(
            (row) => InstitutionBranch.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> addBranch({
    required String institutionId,
    required String name,
    String? city,
    String? addressLine,
    String? phone,
  }) async {
    try {
      await _client.from('institution_branches').insert({
        'institution_id': institutionId,
        'name': name.trim(),
        'city': city?.trim(),
        'address_line': addressLine?.trim(),
        'phone': phone?.trim(),
      });
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> deleteBranch(String branchId) async {
    try {
      await _client.from('institution_branches').delete().eq('id', branchId);
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<List<InstitutionStaffMember>> fetchStaff(String institutionId) async {
    try {
      final rows = await _client
          .from('institution_staff')
          .select('profile_id, title, is_active, profile:profiles(full_name)')
          .eq('institution_id', institutionId)
          .order('joined_at');
      return rows
          .map(
            (row) =>
                InstitutionStaffMember.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> addStaff({
    required String institutionId,
    required String email,
    required String role,
    String? title,
  }) async {
    try {
      await _client.rpc(
        'institution_add_staff',
        params: {
          'p_institution': institutionId,
          'p_email': email.trim(),
          'p_role': role,
          'p_title': title?.trim(),
        },
      );
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> removeStaff({
    required String institutionId,
    required String profileId,
  }) async {
    try {
      await _client.rpc(
        'institution_remove_staff',
        params: {'p_institution': institutionId, 'p_profile': profileId},
      );
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<List<InstitutionShift>> fetchShifts(String institutionId) async {
    try {
      final rows = await _client
          .from('institution_shifts')
          .select(
            'id, profile_id, starts_at, ends_at, note, is_cancelled, profile:profiles(full_name)',
          )
          .eq('institution_id', institutionId)
          .order('starts_at');
      return rows
          .map(
            (row) => InstitutionShift.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> addShift({
    required String institutionId,
    required String profileId,
    required DateTime startsAt,
    required DateTime endsAt,
    String? note,
  }) async {
    try {
      await _client.from('institution_shifts').insert({
        'institution_id': institutionId,
        'profile_id': profileId,
        'starts_at': startsAt.toUtc().toIso8601String(),
        'ends_at': endsAt.toUtc().toIso8601String(),
        'note': note?.trim(),
      });
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> cancelShift(String shiftId) async {
    try {
      await _client
          .from('institution_shifts')
          .update({'is_cancelled': true})
          .eq('id', shiftId);
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<List<InstitutionNurse>> fetchNurses(String institutionId) async {
    try {
      final rows = await _client
          .from('institution_nurses')
          .select('provider_id, provider:providers(display_name)')
          .eq('institution_id', institutionId)
          .eq('is_active', true);
      return rows
          .map(
            (row) => InstitutionNurse.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<List<ServiceRequestItem>> fetchRequests(String institutionId) async {
    try {
      final rows = await _client
          .from('institution_service_requests')
          .select(
            'id, status, created_at, notes, preferred_at, assigned_provider_id, patient:profiles(full_name), service:services(name_ar)',
          )
          .eq('institution_id', institutionId)
          .order('created_at', ascending: false);
      return rows
          .map(
            (row) => ServiceRequestItem.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> assignRequest({
    required String requestId,
    required String providerId,
  }) async {
    try {
      await _client.rpc(
        'institution_assign_request',
        params: {'p_request': requestId, 'p_provider': providerId},
      );
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<List<BookingSummary>> fetchBookings(String institutionId) async {
    try {
      const select =
          'id, booking_number, status, booking_type, price_minor, currency, '
          'scheduled_start, scheduled_end, assigned_staff_profile_id, '
          'provider:providers(display_name), '
          'provider_service:provider_services(service:services(name_ar)), '
          'assigned_staff:profiles!bookings_assigned_staff_profile_id_fkey(full_name), '
          'booking_financials(provider_net_minor)';

      final providerRows = await _client
          .from('providers')
          .select('id')
          .eq('institution_id', institutionId);
      final providerIds = providerRows
          .map((row) => row['id'] as String)
          .toList(growable: false);

      // حجوزات مقدّمي خدمة المؤسسة + حجوزات كُتبت باسم المؤسسة نفسها.
      final byInstitution = await _client
          .from('bookings')
          .select(select)
          .eq('institution_id', institutionId)
          .order('created_at', ascending: false);
      final byProvider = providerIds.isEmpty
          ? const <Map<String, dynamic>>[]
          : await _client
                .from('bookings')
                .select(select)
                .inFilter('provider_id', providerIds)
                .order('created_at', ascending: false);

      final merged = <String, BookingSummary>{};
      for (final row in [...byInstitution, ...byProvider]) {
        final booking = BookingSummary.fromMap(Map<String, dynamic>.from(row));
        merged[booking.id] = booking;
      }
      final bookings = merged.values.toList(growable: false)
        ..sort((a, b) {
          final left = a.scheduledStart;
          final right = b.scheduledStart;
          if (left == null || right == null) return 0;
          return right.compareTo(left);
        });
      return bookings;
    } catch (error) {
      throw _failure(error);
    }
  }

  @override
  Future<void> assignBookingStaff({
    required String bookingId,
    String? profileId,
  }) async {
    try {
      await _client
          .from('bookings')
          .update({'assigned_staff_profile_id': profileId})
          .eq('id', bookingId);
    } catch (error) {
      throw _failure(error);
    }
  }
}
