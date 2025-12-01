import '../core/services/supabase_service.dart';
import '../models/mesa.dart';

class MesaRepository {
  final SupabaseService _supabase;

  MesaRepository(this._supabase);

  /// Get all tables
  Future<List<Mesa>> getAllMesas() async {
    try {
      final response = await _supabase.client
          .from('mesas')
          .select()
          .order('numero', ascending: true);

      return (response as List)
          .map((json) => Mesa.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener mesas: ${e.toString()}');
    }
  }

  /// Get only active tables
  Future<List<Mesa>> getActiveMesas() async {
    try {
      final response = await _supabase.client
          .from('mesas')
          .select()
          .eq('es_activa', true)
          .order('numero', ascending: true);

      return (response as List)
          .map((json) => Mesa.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Error al obtener mesas activas: ${e.toString()}');
    }
  }

  /// Create a new table
  Future<Mesa> createMesa({
    required String numero,
    required int capacidad,
  }) async {
    try {
      final response = await _supabase.client
          .from('mesas')
          .insert({'numero': numero, 'capacidad': capacidad, 'es_activa': true})
          .select()
          .single();

      return Mesa.fromJson(response);
    } catch (e) {
      throw Exception('Error al crear mesa: ${e.toString()}');
    }
  }

  /// Update an existing table
  Future<Mesa> updateMesa({
    required int id,
    String? numero,
    int? capacidad,
    bool? esActiva,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (numero != null) updateData['numero'] = numero;
      if (capacidad != null) updateData['capacidad'] = capacidad;
      if (esActiva != null) updateData['es_activa'] = esActiva;

      final response = await _supabase.client
          .from('mesas')
          .update(updateData)
          .eq('id', id)
          .select()
          .single();

      return Mesa.fromJson(response);
    } catch (e) {
      throw Exception('Error al actualizar mesa: ${e.toString()}');
    }
  }

  /// Toggle table active status
  Future<Mesa> toggleMesaActive(int id, bool esActiva) async {
    return updateMesa(id: id, esActiva: esActiva);
  }

  /// Delete a table (only if not used in reservations)
  Future<void> deleteMesa(int id) async {
    try {
      await _supabase.client.from('mesas').delete().eq('id', id);
    } catch (e) {
      throw Exception('Error al eliminar mesa: ${e.toString()}');
    }
  }
}
