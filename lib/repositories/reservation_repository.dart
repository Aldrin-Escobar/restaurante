import 'dart:math';
import '../core/services/supabase_service.dart';
import '../core/errors/app_exception.dart';
import '../models/reserva.dart';

/// Repository for reservation operations
class ReservationRepository {
  final SupabaseService _supabase;

  ReservationRepository(this._supabase);

  /// Create a new reservation with confirmation code generation
  /// Validates: Requirements 4.1, 4.2, 4.3
  Future<Reserva> createReservation(Reserva reserva) async {
    try {
      // Prepare reservation data
      final reservaData = {
        'cliente_id': reserva.clienteId,
        'mesa_id': reserva.mesaId,
        'fecha_hora': reserva.fechaHora.toIso8601String(),
        'num_personas': reserva.numPersonas,
        'tipo': reserva.tipo,
        'estado': 'PENDIENTE',
        'notas': reserva.notas,
      };

      // Insert reservation into database
      final createdReserva = await _supabase.insert('reservas', reservaData);

      return Reserva.fromJson(createdReserva);
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to create reservation',
        code: 'reservation_creation_error',
      );
    }
  }

  /// Get all reservations for a specific user
  /// Validates: Requirements 4.4, 7.2
  Future<List<Reserva>> getUserReservations(int userId) async {
    try {
      final reservas = await _supabase.select(
        'reservas',
        filters: {'cliente_id': userId},
        orderBy: 'fecha_hora',
        ascending: false,
      );

      return reservas.map((json) => Reserva.fromJson(json)).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to load reservations',
        code: 'reservation_load_error',
      );
    }
  }

  /// Get future reservations for a specific user
  /// Validates: Requirements 4.4
  Future<List<Reserva>> getFutureReservations(int userId) async {
    try {
      final now = DateTime.now().toIso8601String();

      // Query reservations where fecha_hora is in the future
      final reservas = await _supabase.client
          .from('reservas')
          .select()
          .eq('cliente_id', userId)
          .gt('fecha_hora', now)
          .order('fecha_hora', ascending: true);

      return (reservas as List)
          .map((json) => Reserva.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to load future reservations',
        code: 'reservation_load_error',
      );
    }
  }

  /// Cancel a reservation by updating its status to CANCELADA
  /// Validates: Requirements 4.5
  Future<void> cancelReservation(int reservaId) async {
    try {
      await _supabase.update(
        'reservas',
        {'estado': 'CANCELADA'},
        filters: {'id': reservaId},
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to cancel reservation',
        code: 'reservation_cancel_error',
      );
    }
  }

  /// Confirm a reservation by updating its status to CONFIRMADA
  Future<void> confirmReservation(int reservaId) async {
    try {
      await _supabase.update(
        'reservas',
        {'estado': 'CONFIRMADA'},
        filters: {'id': reservaId},
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to confirm reservation',
        code: 'reservation_confirm_error',
      );
    }
  }

  /// Update reservation details
  Future<void> updateReservation({
    required int reservaId,
    DateTime? fechaHora,
    int? numPersonas,
    int? mesaId,
    String? notas,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (fechaHora != null)
        updates['fecha_hora'] = fechaHora.toIso8601String();
      if (numPersonas != null) updates['num_personas'] = numPersonas;
      if (mesaId != null) updates['mesa_id'] = mesaId;
      if (notas != null) updates['notas'] = notas;

      if (updates.isNotEmpty) {
        await _supabase.update('reservas', updates, filters: {'id': reservaId});
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to update reservation',
        code: 'reservation_update_error',
      );
    }
  }

  /// Generate a unique confirmation code for reservations
  /// Format: 6 alphanumeric characters (uppercase)
  /// Validates: Requirements 4.3
  String generateConfirmationCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(
      6,
      (index) => chars[random.nextInt(chars.length)],
    ).join();
  }
}
