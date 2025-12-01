import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../repositories/home_repository.dart';
import '../../models/promocion.dart';
import '../../models/plato_del_dia.dart';
import 'supabase_provider.dart';
import 'storage_provider.dart';

/// Provider for HomeRepository
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(
    ref.read(supabaseServiceProvider),
    ref.read(storageServiceProvider),
  );
});

/// Provider for active promotions
final activePromotionsProvider = FutureProvider<List<Promocion>>((ref) {
  return ref.watch(homeRepositoryProvider).getActivePromotions();
});

/// Provider for today's menu
final todayMenuProvider = FutureProvider<List<PlatoDelDia>>((ref) {
  return ref.watch(homeRepositoryProvider).getTodayMenu();
});
