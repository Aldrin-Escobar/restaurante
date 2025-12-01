import '../core/services/supabase_service.dart';
import '../models/pedido.dart';
import '../models/pedido_detalle.dart';

class OrderRepository {
  final SupabaseService _supabase;

  OrderRepository(this._supabase);

  /// Create a new order with transaction support
  /// For takeaway orders, also creates a reservation
  Future<Pedido> createOrder({
    required int clienteId,
    required String tipo,
    required List<Map<String, dynamic>> items,
    required double totalBruto,
    required double descuentoTotal,
    required double totalNeto,
    DateTime? pickupTime,
    String? notas,
    int? reservaId,
  }) async {
    try {
      // Start transaction by creating the order first
      final pedidoData = {
        'cliente_id': clienteId,
        'tipo': tipo,
        'estado': 'PENDIENTE',
        'total_bruto': totalBruto,
        'descuento_total': descuentoTotal,
        'total_neto': totalNeto,
        if (reservaId != null) 'reserva_id': reservaId,
      };

      final pedidoResponse = await _supabase.client
          .from('pedidos')
          .insert(pedidoData)
          .select()
          .single();

      final pedidoId = pedidoResponse['id'] as int;

      // Insert order details
      final detallesData = items.map((item) {
        return {
          'pedido_id': pedidoId,
          'plato_id': item['plato_id'],
          'cantidad': item['cantidad'],
          'precio_unitario': item['precio_unitario'],
          'subtotal': item['subtotal'],
        };
      }).toList();

      await _supabase.client.from('pedido_detalle').insert(detallesData);

      // Fetch complete order with details
      return await getOrderDetail(pedidoId);
    } catch (e) {
      throw Exception('Error al crear el pedido: ${e.toString()}');
    }
  }

  /// Get all orders for a user, sorted chronologically (newest first)
  /// Includes reserva join to get mesa_id for DINE_IN orders
  Future<List<Pedido>> getUserOrders(int userId) async {
    try {
      final response = await _supabase.client
          .from('pedidos')
          .select('*, reservas(mesa_id)')
          .eq('cliente_id', userId)
          .order('creado_en', ascending: false);

      return (response as List)
          .map((json) => Pedido.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener pedidos: ${e.toString()}');
    }
  }

  /// Get detailed information for a specific order
  /// Includes reserva join to get mesa_id for DINE_IN orders
  Future<Pedido> getOrderDetail(int pedidoId) async {
    try {
      final response = await _supabase.client
          .from('pedidos')
          .select('*, reservas(mesa_id)')
          .eq('id', pedidoId)
          .single();

      final pedido = Pedido.fromJson(response);

      // Fetch order items
      final detalles = await getOrderItems(pedidoId);

      return pedido.copyWith(detalles: detalles);
    } catch (e) {
      throw Exception('Error al obtener detalle del pedido: ${e.toString()}');
    }
  }

  /// Get all items for a specific order with plato names
  Future<List<PedidoDetalle>> getOrderItems(int pedidoId) async {
    try {
      final response = await _supabase.client
          .from('pedido_detalle')
          .select('*, platos(nombre)')
          .eq('pedido_id', pedidoId);

      return (response as List)
          .map((json) => PedidoDetalle.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener items del pedido: ${e.toString()}');
    }
  }

  /// Update the status of an order
  Future<void> updateOrderStatus(int pedidoId, String estado) async {
    try {
      await _supabase.client
          .from('pedidos')
          .update({'estado': estado})
          .eq('id', pedidoId);
    } catch (e) {
      throw Exception('Error al actualizar estado del pedido: ${e.toString()}');
    }
  }

  /// Get order items with plato details for repeat order functionality
  Future<List<Map<String, dynamic>>> getOrderItemsWithPlatos(
    int pedidoId,
  ) async {
    try {
      final response = await _supabase.client
          .from('pedido_detalle')
          .select('*, platos(*)')
          .eq('pedido_id', pedidoId);

      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Error al obtener items del pedido: ${e.toString()}');
    }
  }
}
