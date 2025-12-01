import '../core/services/supabase_service.dart';
import '../core/errors/app_exception.dart';
import '../models/pedido.dart';
import '../models/pedido_detalle.dart';
import '../models/reserva.dart';

/// Repository for kitchen operations
/// Handles order management and today's reservations for kitchen staff
class KitchenRepository {
  final SupabaseService _supabase;

  KitchenRepository(this._supabase);

  /// Get all active orders (PENDIENTE or EN_PREPARACION)
  /// Validates: Requirements 12.1
  Future<List<Pedido>> getActivePedidos() async {
    try {
      final response = await _supabase.client
          .from('pedidos')
          .select()
          .inFilter('estado', ['PENDIENTE', 'EN_PREPARACION'])
          .order('creado_en', ascending: true);

      return (response as List)
          .map((json) => Pedido.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to load active orders',
        code: 'kitchen_load_error',
      );
    }
  }

  /// Get orders filtered by specific status
  /// Validates: Requirements 12.3
  Future<List<Pedido>> getPedidosByStatus(String estado) async {
    try {
      final response = await _supabase.client
          .from('pedidos')
          .select()
          .eq('estado', estado)
          .order('creado_en', ascending: true);

      return (response as List)
          .map((json) => Pedido.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to load orders by status',
        code: 'kitchen_filter_error',
      );
    }
  }

  /// Update order status and track responsible kitchen staff
  /// Validates: Requirements 12.4, 12.5
  Future<void> updatePedidoStatus({
    required int pedidoId,
    required String estado,
    required int userId,
  }) async {
    try {
      final updateData = <String, dynamic>{'estado': estado};

      // Track responsible user when moving to EN_PREPARACION
      if (estado == 'EN_PREPARACION') {
        updateData['cocina_responsable'] = userId;
      }

      await _supabase.client
          .from('pedidos')
          .update(updateData)
          .eq('id', pedidoId);

      // TODO: Trigger notification when status changes to LISTO for TAKEAWAY orders
      // This will be implemented in the Notifications Module (Task 10)
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to update order status',
        code: 'kitchen_update_error',
      );
    }
  }

  /// Get today's reservations (tipo MESA only)
  /// Validates: Requirements 13.1
  Future<List<Reserva>> getTodayReservations() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

      final response = await _supabase.client
          .from('reservas')
          .select()
          .eq('tipo', 'MESA')
          .gte('fecha_hora', startOfDay.toIso8601String())
          .lte('fecha_hora', endOfDay.toIso8601String())
          .order('fecha_hora', ascending: true);

      return (response as List)
          .map((json) => Reserva.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to load today\'s reservations',
        code: 'kitchen_reservations_error',
      );
    }
  }

  /// Update reservation status (for client arrival or no-show)
  /// Validates: Requirements 13.3, 13.4
  Future<void> updateReservationStatus({
    required int reservaId,
    required String estado,
  }) async {
    try {
      await _supabase.client
          .from('reservas')
          .update({'estado': estado})
          .eq('id', reservaId);
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to update reservation status',
        code: 'kitchen_reservation_update_error',
      );
    }
  }

  /// Get order details with all items
  /// Validates: Requirements 12.2
  Future<Pedido> getPedidoDetail(int pedidoId) async {
    try {
      final response = await _supabase.client
          .from('pedidos')
          .select()
          .eq('id', pedidoId)
          .single();

      final pedido = Pedido.fromJson(response);

      // Fetch order items with plato details
      final detallesResponse = await _supabase.client
          .from('pedido_detalle')
          .select('*, platos(*)')
          .eq('pedido_id', pedidoId);

      final detalles = (detallesResponse as List)
          .map((json) => PedidoDetalle.fromJson(json))
          .toList();

      return pedido.copyWith(detalles: detalles);
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException(
        'Failed to load order detail',
        code: 'kitchen_detail_error',
      );
    }
  }

  /// Watch active orders in realtime
  /// Returns a stream that updates when orders change
  Stream<List<Pedido>> watchActivePedidos() {
    return _supabase.client
        .from('pedidos')
        .stream(primaryKey: ['id'])
        .inFilter('estado', ['PENDIENTE', 'EN_PREPARACION'])
        .order('creado_en', ascending: true)
        .map((data) => data.map((json) => Pedido.fromJson(json)).toList());
  }
}
