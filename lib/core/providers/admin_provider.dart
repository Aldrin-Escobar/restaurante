import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../repositories/admin_repository.dart';
import '../../models/stock_ingrediente.dart';
import 'supabase_provider.dart';

/// Provider for AdminRepository
final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.read(supabaseServiceProvider));
});

/// Provider for stock list
/// Validates: Requirements 11.1
final stockProvider = FutureProvider<List<StockIngredienteWithDetails>>((ref) {
  return ref.watch(adminRepositoryProvider).getStock();
});

/// Provider for low stock items
/// Validates: Requirements 11.3
final lowStockProvider = FutureProvider<List<StockIngredienteWithDetails>>((
  ref,
) {
  return ref.watch(adminRepositoryProvider).getLowStockItems();
});

/// Provider for ingredientes with stock (unified view)
final ingredientesConStockProvider = FutureProvider<List<IngredienteConStock>>((
  ref,
) async {
  final supabase = ref.watch(supabaseServiceProvider);

  final response = await supabase.client
      .from('ingredientes')
      .select('*, stock_ingrediente(*)')
      .order('nombre');

  final records = List<Map<String, dynamic>>.from(response);
  return records.map((json) => IngredienteConStock.fromJson(json)).toList();
});
