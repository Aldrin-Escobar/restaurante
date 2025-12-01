import '../core/services/supabase_service.dart';
import '../core/errors/app_exception.dart';

/// Repository for employee operations
/// Handles quick stock management for marking items unavailable
class EmployeeRepository {
  final SupabaseService _supabase;

  EmployeeRepository(this._supabase);

  // ============================================
  // QUICK STOCK MANAGEMENT
  // ============================================

  /// Mark a plato as unavailable (set es_activo = false)
  /// Validates: Requirements 14.1, 14.3
  Future<void> markPlatoUnavailable(int platoId) async {
    try {
      await _supabase.update(
        'platos',
        {'es_activo': false},
        filters: {'id': platoId},
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to mark plato as unavailable',
        code: 'mark_plato_unavailable_error',
        originalError: e,
      );
    }
  }

  /// Mark an ingredient as unavailable (set cantidad_actual = 0)
  /// Validates: Requirements 14.2
  Future<void> markIngredientUnavailable(int ingredienteId) async {
    try {
      // Find the stock record for this ingredient
      final stockRecords = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('stock_ingrediente')
            .select()
            .eq('ingrediente_id', ingredienteId);
        return List<Map<String, dynamic>>.from(response);
      });

      if (stockRecords.isEmpty) {
        throw ValidationException(
          'No stock record found for ingredient $ingredienteId',
        );
      }

      final stockId = stockRecords.first['id'] as int;

      // Update the stock to 0
      await _supabase.executeQuery(() async {
        await _supabase.client
            .from('stock_ingrediente')
            .update({
              'cantidad_actual': 0,
              'actualizado_en': DateTime.now().toIso8601String(),
            })
            .eq('id', stockId);
      });
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to mark ingredient as unavailable',
        code: 'mark_ingredient_unavailable_error',
        originalError: e,
      );
    }
  }

  /// Restore plato availability (set es_activo = true)
  /// Validates: Requirements 14.4
  Future<void> restorePlatoAvailability(int platoId) async {
    try {
      await _supabase.update(
        'platos',
        {'es_activo': true},
        filters: {'id': platoId},
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to restore plato availability',
        code: 'restore_plato_availability_error',
        originalError: e,
      );
    }
  }

  /// Get all platos for quick stock management
  /// Returns platos with their current availability status
  Future<List<Map<String, dynamic>>> getAllPlatosForStockManagement() async {
    try {
      final platos = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('platos')
            .select('id, nombre, es_activo, categorias_plato!inner(nombre)')
            .order('nombre');
        return List<Map<String, dynamic>>.from(response);
      });

      return platos;
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to get platos for stock management',
        code: 'get_platos_stock_management_error',
        originalError: e,
      );
    }
  }

  /// Get all ingredients for quick stock management
  /// Returns ingredients with their current stock status
  Future<List<Map<String, dynamic>>>
  getAllIngredientsForStockManagement() async {
    try {
      final ingredients = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('stock_ingrediente')
            .select('*, ingredientes!inner(id, nombre, unidad_medida)')
            .order('ingredientes(nombre)');
        return List<Map<String, dynamic>>.from(response);
      });

      return ingredients;
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to get ingredients for stock management',
        code: 'get_ingredients_stock_management_error',
        originalError: e,
      );
    }
  }
}
