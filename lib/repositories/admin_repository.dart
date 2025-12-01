import '../core/services/supabase_service.dart';
import '../core/errors/app_exception.dart';
import '../models/plato.dart';
import '../models/promocion.dart';
import '../models/plato_del_dia.dart';
import '../models/stock_ingrediente.dart';
import '../models/ingrediente.dart';

/// Model for plato-ingrediente relationship
class PlatoIngrediente {
  final int ingredienteId;
  final double cantidad;

  PlatoIngrediente({required this.ingredienteId, required this.cantidad});

  Map<String, dynamic> toJson() {
    return {'ingrediente_id': ingredienteId, 'cantidad': cantidad};
  }
}

/// Repository for admin operations
/// Handles platos management, promotions, daily menu, and stock
class AdminRepository {
  final SupabaseService _supabase;

  AdminRepository(this._supabase);

  // ============================================
  // PLATOS MANAGEMENT
  // ============================================

  /// Create a new plato
  /// Validates: Requirements 9.1
  Future<Plato> createPlato(Plato plato) async {
    try {
      final platoData = {
        'nombre': plato.nombre,
        'descripcion': plato.descripcion,
        'precio_base': plato.precioBase,
        'categoria_id': plato.categoriaId,
        'foto': plato.foto,
        'es_activo': true,
      };

      final createdRecord = await _supabase.insert('platos', platoData);

      return Plato.fromJson(createdRecord);
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to create plato',
        code: 'create_plato_error',
        originalError: e,
      );
    }
  }

  /// Update an existing plato
  /// Validates: Requirements 9.2
  Future<Plato> updatePlato(Plato plato) async {
    try {
      final platoData = {
        'nombre': plato.nombre,
        'descripcion': plato.descripcion,
        'precio_base': plato.precioBase,
        'categoria_id': plato.categoriaId,
        'foto': plato.foto,
        'es_activo': plato.esActivo,
      };

      final updatedRecord = await _supabase.update(
        'platos',
        platoData,
        filters: {'id': plato.id},
      );

      return Plato.fromJson(updatedRecord);
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to update plato',
        code: 'update_plato_error',
        originalError: e,
      );
    }
  }

  /// Deactivate a plato (set es_activo to false)
  /// Validates: Requirements 9.3
  Future<void> deactivatePlato(int platoId) async {
    try {
      await _supabase.update(
        'platos',
        {'es_activo': false},
        filters: {'id': platoId},
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to deactivate plato',
        code: 'deactivate_plato_error',
        originalError: e,
      );
    }
  }

  /// Delete a plato with validation against active orders
  /// Validates: Requirements 9.4
  Future<void> deletePlato(int platoId) async {
    try {
      // Check if plato exists in active orders
      final activeOrders = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('pedido_detalle')
            .select('pedido_id, pedidos!inner(estado)')
            .eq('plato_id', platoId);
        return List<Map<String, dynamic>>.from(response);
      });

      // Filter for orders that are not ENTREGADO or CANCELADO
      final hasActiveOrders = activeOrders.any((order) {
        final pedido = order['pedidos'] as Map<String, dynamic>;
        final estado = pedido['estado'] as String;
        return estado != 'ENTREGADO' && estado != 'CANCELADO';
      });

      if (hasActiveOrders) {
        throw ValidationException(
          'Cannot delete plato: it exists in active orders',
        );
      }

      // Delete the plato
      await _supabase.executeQuery(() async {
        await _supabase.client.from('platos').delete().eq('id', platoId);
      });
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to delete plato',
        code: 'delete_plato_error',
        originalError: e,
      );
    }
  }

  /// Update plato ingredients
  /// Validates: Requirements 9.5
  Future<void> updatePlatoIngredients(
    int platoId,
    List<PlatoIngrediente> ingredientes,
  ) async {
    try {
      // First, delete all existing ingredients for this plato
      await _supabase.executeQuery(() async {
        await _supabase.client
            .from('plato_ingrediente')
            .delete()
            .eq('plato_id', platoId);
      });

      // Then, insert the new ingredients
      if (ingredientes.isNotEmpty) {
        final ingredientesData = ingredientes.map((ing) {
          return {
            'plato_id': platoId,
            'ingrediente_id': ing.ingredienteId,
            'cantidad': ing.cantidad,
          };
        }).toList();

        await _supabase.executeQuery(() async {
          await _supabase.client
              .from('plato_ingrediente')
              .insert(ingredientesData);
        });
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to update plato ingredients',
        code: 'update_plato_ingredients_error',
        originalError: e,
      );
    }
  }

  // ============================================
  // PROMOTIONS MANAGEMENT
  // ============================================

  /// Create a new promotion
  /// Validates: Requirements 10.1
  Future<Promocion> createPromotion(Promocion promocion) async {
    try {
      final promocionData = {
        'titulo': promocion.titulo,
        'descripcion': promocion.descripcion,
        'tipo_descuento': promocion.tipoDescuento,
        'valor_descuento': promocion.valorDescuento,
        'fecha_inicio': promocion.fechaInicio.toIso8601String().split('T')[0],
        'fecha_fin': promocion.fechaFin?.toIso8601String().split('T')[0],
        'es_activo': true,
      };

      final createdRecord = await _supabase.insert(
        'promociones',
        promocionData,
      );

      return Promocion.fromJson(createdRecord);
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to create promotion',
        code: 'create_promotion_error',
        originalError: e,
      );
    }
  }

  /// Assign platos to a promotion
  /// Validates: Requirements 10.2
  Future<void> assignPlatosToPromotion(
    int promocionId,
    List<int> platoIds,
  ) async {
    try {
      // First, delete all existing plato assignments for this promotion
      await _supabase.executeQuery(() async {
        await _supabase.client
            .from('promocion_plato')
            .delete()
            .eq('promocion_id', promocionId);
      });

      // Then, insert the new plato assignments
      if (platoIds.isNotEmpty) {
        final promocionPlatoData = platoIds.map((platoId) {
          return {'promocion_id': promocionId, 'plato_id': platoId};
        }).toList();

        await _supabase.executeQuery(() async {
          await _supabase.client
              .from('promocion_plato')
              .insert(promocionPlatoData);
        });
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to assign platos to promotion',
        code: 'assign_platos_promotion_error',
        originalError: e,
      );
    }
  }

  /// Get platos assigned to a specific promotion
  /// Validates: Requirements 10.2
  Future<List<int>> getPlatosForPromotion(int promocionId) async {
    try {
      final results = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('promocion_plato')
            .select('plato_id')
            .eq('promocion_id', promocionId);
        return List<Map<String, dynamic>>.from(response);
      });

      return results.map((item) => item['plato_id'] as int).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to get platos for promotion',
        code: 'get_platos_promotion_error',
        originalError: e,
      );
    }
  }

  /// Configure daily menu for a specific date
  /// Validates: Requirements 10.3
  Future<void> configureDailyMenu(
    DateTime fecha,
    List<MenuDiaItem> items,
  ) async {
    try {
      final fechaStr = fecha.toIso8601String().split('T')[0];

      // First, delete all existing menu items for this date
      await _supabase.executeQuery(() async {
        await _supabase.client.from('menus_dia').delete().eq('fecha', fechaStr);
      });

      // Then, insert the new menu items
      if (items.isNotEmpty) {
        final menuDiaData = items.map((item) {
          return {
            'fecha': fechaStr,
            'plato_id': item.platoId,
            'precio': item.precio,
            'es_especial': item.esEspecial,
          };
        }).toList();

        await _supabase.executeQuery(() async {
          await _supabase.client.from('menus_dia').insert(menuDiaData);
        });
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to configure daily menu',
        code: 'configure_daily_menu_error',
        originalError: e,
      );
    }
  }

  /// Get menu calendar for a date range
  /// Validates: Requirements 10.4
  Future<Map<DateTime, List<PlatoDelDia>>> getMenuCalendar(
    DateTime inicio,
    DateTime fin,
  ) async {
    try {
      final inicioStr = inicio.toIso8601String().split('T')[0];
      final finStr = fin.toIso8601String().split('T')[0];

      final menuItems = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('menus_dia')
            .select('*, platos!inner(*)')
            .gte('fecha', inicioStr)
            .lte('fecha', finStr)
            .order('fecha');
        return List<Map<String, dynamic>>.from(response);
      });

      // Group by date
      final Map<DateTime, List<PlatoDelDia>> calendar = {};

      for (final item in menuItems) {
        final fecha = DateTime.parse(item['fecha'] as String);
        final platoData = item['platos'] as Map<String, dynamic>;

        final platoDelDia = PlatoDelDia(
          id: item['id'] as int,
          plato: Plato.fromJson(platoData),
          fecha: fecha,
          precio: (item['precio'] as num).toDouble(),
          esEspecial: item['es_especial'] as bool? ?? false,
        );

        if (!calendar.containsKey(fecha)) {
          calendar[fecha] = [];
        }
        calendar[fecha]!.add(platoDelDia);
      }

      return calendar;
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to get menu calendar',
        code: 'get_menu_calendar_error',
        originalError: e,
      );
    }
  }

  /// Check and automatically expire promotions
  /// Validates: Requirements 10.5
  Future<void> checkPromotionExpiration() async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      // Update promotions where fecha_fin < today and es_activo is still true
      await _supabase.executeQuery(() async {
        await _supabase.client
            .from('promociones')
            .update({'es_activo': false})
            .lt('fecha_fin', today)
            .eq('es_activo', true);
      });
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to check promotion expiration',
        code: 'check_promotion_expiration_error',
        originalError: e,
      );
    }
  }

  // ============================================
  // STOCK MANAGEMENT
  // ============================================

  /// Get all stock with ingrediente details
  /// Validates: Requirements 11.1
  Future<List<StockIngredienteWithDetails>> getStock() async {
    try {
      final stockItems = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('stock_ingrediente')
            .select('*, ingredientes!inner(*)')
            .order('ingrediente_id');
        return List<Map<String, dynamic>>.from(response);
      });

      return stockItems.map((item) {
        final ingredienteData = item['ingredientes'] as Map<String, dynamic>;
        return StockIngredienteWithDetails(
          stock: StockIngrediente.fromJson(item),
          ingrediente: Ingrediente.fromJson(ingredienteData),
        );
      }).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to get stock',
        code: 'get_stock_error',
        originalError: e,
      );
    }
  }

  /// Adjust stock with audit trail
  /// Validates: Requirements 11.2, 11.4, 11.5
  Future<void> adjustStock(
    int ingredienteId,
    double cantidad,
    int userId,
  ) async {
    try {
      // Get current stock
      final currentStock = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('stock_ingrediente')
            .select()
            .eq('ingrediente_id', ingredienteId)
            .single();
        return response;
      });

      final currentCantidad = (currentStock['cantidad_actual'] as num)
          .toDouble();
      final newCantidad = currentCantidad + cantidad;

      // Validate that stock doesn't go negative
      if (newCantidad < 0) {
        throw ValidationException(
          'Stock cannot be negative. Current: $currentCantidad, Adjustment: $cantidad',
        );
      }

      // Update stock with audit trail
      await _supabase.executeQuery(() async {
        await _supabase.client
            .from('stock_ingrediente')
            .update({
              'cantidad_actual': newCantidad,
              'actualizado_por': userId,
              'actualizado_en': DateTime.now().toIso8601String(),
            })
            .eq('ingrediente_id', ingredienteId);
      });
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to adjust stock',
        code: 'adjust_stock_error',
        originalError: e,
      );
    }
  }

  /// Get low stock items (cantidad_actual <= stock_minimo)
  /// Validates: Requirements 11.3
  Future<List<StockIngredienteWithDetails>> getLowStockItems() async {
    try {
      final stockItems = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('stock_ingrediente')
            .select('*, ingredientes!inner(*)')
            .order('ingrediente_id');
        return List<Map<String, dynamic>>.from(response);
      });

      // Filter for low stock items
      final lowStockItems = stockItems.where((item) {
        final cantidadActual = (item['cantidad_actual'] as num).toDouble();
        final stockMinimo = (item['stock_minimo'] as num).toDouble();
        return cantidadActual <= stockMinimo;
      }).toList();

      return lowStockItems.map((item) {
        final ingredienteData = item['ingredientes'] as Map<String, dynamic>;
        return StockIngredienteWithDetails(
          stock: StockIngrediente.fromJson(item),
          ingrediente: Ingrediente.fromJson(ingredienteData),
        );
      }).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to get low stock items',
        code: 'get_low_stock_error',
        originalError: e,
      );
    }
  }
}

/// Model for menu dia item configuration
class MenuDiaItem {
  final int platoId;
  final double precio;
  final bool esEspecial;

  MenuDiaItem({
    required this.platoId,
    required this.precio,
    this.esEspecial = false,
  });
}

/// Model for stock with ingrediente details
class StockIngredienteWithDetails {
  final StockIngrediente stock;
  final Ingrediente ingrediente;

  StockIngredienteWithDetails({required this.stock, required this.ingrediente});

  /// Check if this item is low stock
  bool get isLowStock => stock.cantidadActual <= stock.stockMinimo;
}
