import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../repositories/catalog_repository.dart';
import '../../models/plato.dart';
import '../../models/categoria.dart';
import 'supabase_provider.dart';
import 'storage_provider.dart';

/// Filter options for catalog queries
class CatalogFilter {
  final int? categoryId;
  final bool onlyPromotions;

  const CatalogFilter({this.categoryId, this.onlyPromotions = false});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CatalogFilter &&
          runtimeType == other.runtimeType &&
          categoryId == other.categoryId &&
          onlyPromotions == other.onlyPromotions;

  @override
  int get hashCode => categoryId.hashCode ^ onlyPromotions.hashCode;
}

/// Provider for CatalogRepository
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(
    ref.read(supabaseServiceProvider),
    ref.read(storageServiceProvider),
  );
});

/// Provider for categories list
final categoriesProvider = FutureProvider<List<Categoria>>((ref) {
  return ref.watch(catalogRepositoryProvider).getCategories();
});

/// Provider for platos with optional filters
/// Supports filtering by category or showing only promotions
final platosProvider = FutureProvider.family<List<Plato>, CatalogFilter>((
  ref,
  filter,
) {
  final repo = ref.watch(catalogRepositoryProvider);

  if (filter.categoryId != null) {
    return repo.getPlatosByCategory(filter.categoryId!);
  } else if (filter.onlyPromotions) {
    return repo.getPlatosInPromotion();
  }

  return repo.getAllPlatos();
});

/// Provider for plato detail
final platoDetailProvider = FutureProvider.family<Plato, int>((ref, platoId) {
  return ref.watch(catalogRepositoryProvider).getPlatoDetail(platoId);
});

/// Provider for all platos (including inactive ones for admin)
final allPlatosProvider = FutureProvider<List<Plato>>((ref) {
  return ref.watch(catalogRepositoryProvider).getAllPlatos();
});
