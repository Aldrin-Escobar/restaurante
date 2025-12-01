import '../core/services/supabase_service.dart';
import '../core/services/storage_service.dart';
import '../core/errors/app_exception.dart';
import '../models/plato.dart';
import '../models/categoria.dart';
import '../models/ingrediente.dart';

/// Repository for catalog operations
/// Handles platos, categories, and promotions with offline support
class CatalogRepository {
  final SupabaseService _supabase;
  final StorageService _storage;

  CatalogRepository(this._supabase, this._storage);

  /// Get all active platos (es_activo = true)
  /// Validates: Requirements 3.1
  /// Supports offline mode with cached data
  Future<List<Plato>> getAllPlatos({bool forceRefresh = false}) async {
    try {
      // Try to fetch from network
      final records = await _supabase.select(
        'platos',
        filters: {'es_activo': true},
      );

      // Cache the results
      await _storage.cachePlatos(records);

      return records.map((json) => Plato.fromJson(json)).toList();
    } catch (e) {
      // If network fails, try to use cached data
      final cachedData = await _storage.getCachedPlatos();
      if (cachedData != null) {
        return cachedData
            .where((json) => json['es_activo'] == true)
            .map((json) => Plato.fromJson(json))
            .toList();
      }

      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to load platos and no cached data available',
        code: 'get_platos_error',
        originalError: e,
      );
    }
  }

  /// Get platos filtered by category
  /// Validates: Requirements 3.2
  Future<List<Plato>> getPlatosByCategory(int categoryId) async {
    try {
      final records = await _supabase.select(
        'platos',
        filters: {'es_activo': true, 'categoria_id': categoryId},
      );

      return records.map((json) => Plato.fromJson(json)).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to load platos by category',
        code: 'get_platos_by_category_error',
        originalError: e,
      );
    }
  }

  /// Get platos that are in active promotions
  /// Validates: Requirements 3.3
  Future<List<Plato>> getPlatosInPromotion() async {
    try {
      // First, get active promotion IDs
      final now = DateTime.now();
      final today = DateTime(
        now.year,
        now.month,
        now.day,
      ).toIso8601String().split('T')[0];

      // Get active promotions
      final activePromotions = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('promociones')
            .select('id')
            .eq('es_activo', true)
            .lte('fecha_inicio', today)
            .or('fecha_fin.is.null,fecha_fin.gte.$today');
        return List<Map<String, dynamic>>.from(response);
      });

      if (activePromotions.isEmpty) {
        return [];
      }

      final promotionIds = activePromotions.map((p) => p['id']).toList();

      // Get plato IDs from promocion_plato
      final platoPromotions = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('promocion_plato')
            .select('plato_id')
            .inFilter('promocion_id', promotionIds);
        return List<Map<String, dynamic>>.from(response);
      });

      if (platoPromotions.isEmpty) {
        return [];
      }

      final platoIds = platoPromotions.map((pp) => pp['plato_id']).toList();

      // Get platos
      final records = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('platos')
            .select()
            .eq('es_activo', true)
            .inFilter('id', platoIds);
        return List<Map<String, dynamic>>.from(response);
      });

      return records.map((json) => Plato.fromJson(json)).toList();
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to load platos in promotion',
        code: 'get_platos_in_promotion_error',
        originalError: e,
      );
    }
  }

  /// Get detailed information for a specific plato
  /// Includes ingredients and active promotion if applicable
  /// Validates: Requirements 3.4, 3.5
  Future<Plato> getPlatoDetail(int platoId) async {
    try {
      // Get plato basic info
      final platoRecords = await _supabase.select(
        'platos',
        filters: {'id': platoId},
        limit: 1,
      );

      if (platoRecords.isEmpty) {
        throw ValidationException('Plato not found');
      }

      final platoJson = Map<String, dynamic>.from(platoRecords.first);

      // Get ingredients for this plato
      final ingredientRecords = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('plato_ingrediente')
            .select(
              'cantidad, ingredientes(id, nombre, unidad_medida, costo_unitario)',
            )
            .eq('plato_id', platoId);
        return List<Map<String, dynamic>>.from(response);
      });

      if (ingredientRecords.isNotEmpty) {
        final ingredientes = ingredientRecords.map((record) {
          final ingredienteData =
              record['ingredientes'] as Map<String, dynamic>;
          ingredienteData['cantidad'] = record['cantidad'];
          return Ingrediente.fromJson(ingredienteData);
        }).toList();

        platoJson['ingredientes'] = ingredientes
            .map((i) => i.toJson())
            .toList();
      }

      // Check if plato has an active promotion
      final now = DateTime.now();
      final today = DateTime(
        now.year,
        now.month,
        now.day,
      ).toIso8601String().split('T')[0];

      final promotionRecords = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('promocion_plato')
            .select(
              'promociones(id, titulo, descripcion, tipo_descuento, valor_descuento, fecha_inicio, fecha_fin, es_activo)',
            )
            .eq('plato_id', platoId);
        return List<Map<String, dynamic>>.from(response);
      });

      if (promotionRecords.isNotEmpty) {
        for (final record in promotionRecords) {
          final promocion = record['promociones'] as Map<String, dynamic>?;
          if (promocion != null && promocion['es_activo'] == true) {
            final fechaInicio = promocion['fecha_inicio'] as String;
            final fechaFin = promocion['fecha_fin'] as String?;

            if (fechaInicio.compareTo(today) <= 0 &&
                (fechaFin == null || fechaFin.compareTo(today) >= 0)) {
              platoJson['promocion_activa'] = promocion;
              break;
            }
          }
        }
      }

      return Plato.fromJson(platoJson);
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to load plato detail',
        code: 'get_plato_detail_error',
        originalError: e,
      );
    }
  }

  /// Get all categories
  /// Validates: Requirements 3.1, 3.2
  /// Supports offline mode with cached data
  Future<List<Categoria>> getCategories({bool forceRefresh = false}) async {
    try {
      // Try to fetch from network
      final records = await _supabase.select('categorias_plato');

      // Cache the results
      await _storage.cacheCategorias(records);

      return records.map((json) => Categoria.fromJson(json)).toList();
    } catch (e) {
      // If network fails, try to use cached data
      final cachedData = await _storage.getCachedCategorias();
      if (cachedData != null) {
        return cachedData.map((json) => Categoria.fromJson(json)).toList();
      }

      if (e is AppException) rethrow;
      throw NetworkException(
        'Failed to load categories and no cached data available',
        code: 'get_categories_error',
        originalError: e,
      );
    }
  }
}
