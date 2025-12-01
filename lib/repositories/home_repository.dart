import '../core/services/supabase_service.dart';
import '../core/services/storage_service.dart';
import '../models/promocion.dart';
import '../models/plato_del_dia.dart';
import '../models/pedido.dart';

/// Repository for home screen data operations with offline support
class HomeRepository {
  final SupabaseService _supabase;
  final StorageService _storage;

  HomeRepository(this._supabase, this._storage);

  /// Get active promotions with date and active filters
  /// Returns promotions where es_activo is TRUE and current date is between fecha_inicio and fecha_fin
  /// Supports offline mode with cached data
  Future<List<Promocion>> getActivePromotions({
    bool forceRefresh = false,
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayStr = today.toIso8601String().split('T')[0];

    try {
      final data = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('promociones')
            .select()
            .eq('es_activo', true)
            .lte('fecha_inicio', todayStr)
            .or('fecha_fin.is.null,fecha_fin.gte.$todayStr')
            .order('fecha_inicio', ascending: false);

        return List<Map<String, dynamic>>.from(response);
      });

      // Cache the results
      await _storage.cachePromociones(data);

      return data.map((json) => Promocion.fromJson(json)).toList();
    } catch (e) {
      // If network fails, try to use cached data
      final cachedData = await _storage.getCachedPromociones();
      if (cachedData != null) {
        // Filter cached data for active promotions
        return cachedData
            .where((json) {
              if (json['es_activo'] != true) return false;

              final fechaInicio = json['fecha_inicio'] as String?;
              final fechaFin = json['fecha_fin'] as String?;

              if (fechaInicio == null) return false;
              if (fechaInicio.compareTo(todayStr) > 0) return false;
              if (fechaFin != null && fechaFin.compareTo(todayStr) < 0)
                return false;

              return true;
            })
            .map((json) => Promocion.fromJson(json))
            .toList();
      }

      rethrow;
    }
  }

  /// Get today's menu items for current date
  /// Returns platos from menus_dia where fecha equals today
  /// Supports offline mode with cached data
  Future<List<PlatoDelDia>> getTodayMenu({bool forceRefresh = false}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayStr = today.toIso8601String().split('T')[0];

    try {
      final data = await _supabase.executeQuery(() async {
        final response = await _supabase.client
            .from('menus_dia')
            .select('*, plato:platos(*)')
            .eq('fecha', todayStr)
            .order('es_especial', ascending: false);

        return List<Map<String, dynamic>>.from(response);
      });

      // Cache the results
      await _storage.cacheMenuDia(data);

      return data.map((json) {
        // Flatten the plato data for easier parsing
        final platoData = json['plato'] as Map<String, dynamic>;
        return PlatoDelDia.fromJson({
          'id': json['id'],
          'fecha': json['fecha'],
          'precio': json['precio'],
          'es_especial': json['es_especial'],
          'plato': platoData,
        });
      }).toList();
    } catch (e) {
      // If network fails, try to use cached data
      final cachedData = await _storage.getCachedMenuDia();
      if (cachedData != null) {
        // Filter cached data for today's menu
        return cachedData.where((json) => json['fecha'] == todayStr).map((
          json,
        ) {
          final platoData = json['plato'] as Map<String, dynamic>;
          return PlatoDelDia.fromJson({
            'id': json['id'],
            'fecha': json['fecha'],
            'precio': json['precio'],
            'es_especial': json['es_especial'],
            'plato': platoData,
          });
        }).toList();
      }

      rethrow;
    }
  }

  /// Get the last order for a specific user
  /// Returns the most recent pedido for the user, or null if no orders exist
  Future<Pedido?> getLastOrder(int userId) async {
    final data = await _supabase.executeQuery(() async {
      final response = await _supabase.client
          .from('pedidos')
          .select('*, detalles:pedido_detalle(*)')
          .eq('cliente_id', userId)
          .order('creado_en', ascending: false)
          .limit(1);

      return List<Map<String, dynamic>>.from(response);
    });

    if (data.isEmpty) {
      return null;
    }

    return Pedido.fromJson(data.first);
  }
}
