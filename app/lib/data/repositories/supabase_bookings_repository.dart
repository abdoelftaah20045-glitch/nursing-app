import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/booking_summary.dart';
import '../models/provider_contact.dart';
import 'bookings_repository.dart';

class SupabaseBookingsRepository implements BookingsRepository {
  SupabaseBookingsRepository(this._client);

  final sb.SupabaseClient _client;

  static const String _select = '''
    id, booking_number, status, booking_type, scheduled_start, scheduled_end,
    price_minor, currency,
    provider:providers(display_name),
    provider_service:provider_services(service:services(name_ar, name_en)),
    booking_financials(provider_net_minor)
  ''';

  @override
  Future<List<BookingSummary>> fetchForPatient(String patientId) async {
    try {
      final rows = await _client
          .from('bookings')
          .select(_select)
          .eq('patient_id', patientId)
          .order('scheduled_start', ascending: false);
      return rows
          .map((row) => BookingSummary.fromMap(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } catch (error) {
      throw BookingsFailure(detail: error.toString());
    }
  }

  @override
  Future<void> updateStatus(String bookingId, String status) async {
    try {
      await _client
          .from('bookings')
          .update({'status': status})
          .eq('id', bookingId);
    } catch (error) {
      throw BookingsFailure(detail: error.toString());
    }
  }

  @override
  Future<List<BookingSummary>> fetchForProvider(String providerId) async {
    try {
      final rows = await _client
          .from('bookings')
          .select(_select)
          .eq('provider_id', providerId)
          .order('scheduled_start', ascending: true);
      return rows
          .map((row) => BookingSummary.fromMap(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } catch (error) {
      throw BookingsFailure(detail: error.toString());
    }
  }

  @override
  Future<String> create({
    required String providerId,
    required String providerServiceId,
    required DateTime scheduledStart,
    String? patientAddressLine,
    String? notes,
    String bookingType = 'scheduled',
  }) async {
    try {
      final end = scheduledStart.add(const Duration(minutes: 45));
      final row = await _client
          .from('bookings')
          .insert({
            'provider_id': providerId,
            'provider_service_id': providerServiceId,
            'booking_type': bookingType,
            'status': 'requested',
            'scheduled_start': scheduledStart.toUtc().toIso8601String(),
            'scheduled_end': end.toUtc().toIso8601String(),
            'patient_address_line': patientAddressLine,
            'notes': notes,
          })
          .select('id')
          .single();
      return row['id'] as String;
    } catch (error) {
      throw BookingsFailure(detail: error.toString());
    }
  }

  @override
  Future<ProviderContact?> fetchProviderContact(String bookingId) async {
    try {
      final rows = await _client.rpc(
        'booking_provider_contact',
        params: {'p_booking': bookingId},
      );
      final list = (rows as List);
      if (list.isEmpty) return null;
      return ProviderContact.fromMap(
        Map<String, dynamic>.from(list.first as Map),
      );
    } catch (error) {
      throw BookingsFailure(detail: error.toString());
    }
  }
}
