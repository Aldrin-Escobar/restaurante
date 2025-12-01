import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/mesa.dart';
import '../../repositories/mesa_repository.dart';
import 'supabase_provider.dart';

/// Provider for MesaRepository
final mesaRepositoryProvider = Provider<MesaRepository>((ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return MesaRepository(supabase);
});

/// Provider for all tables
final allMesasProvider = FutureProvider<List<Mesa>>((ref) async {
  final repository = ref.watch(mesaRepositoryProvider);
  return repository.getAllMesas();
});

/// Provider for active tables only
final activeMesasProvider = FutureProvider<List<Mesa>>((ref) async {
  final repository = ref.watch(mesaRepositoryProvider);
  return repository.getActiveMesas();
});
