import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/catalog_provider.dart';
import '../../models/plato.dart';
import '../../models/categoria.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/empty_state_widget.dart';
import '../../widgets/shared/error_widget.dart';
import '../../widgets/shared/offline_banner.dart';
import 'plato_detail_bottom_sheet.dart';

/// Catalog screen with grid/list view toggle and filters
class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  bool _isGridView = true;
  int? _selectedCategoryId;
  bool _showOnlyPromotions = false;

  @override
  Widget build(BuildContext context) {
    final filter = CatalogFilter(
      categoryId: _selectedCategoryId,
      onlyPromotions: _showOnlyPromotions,
    );

    final platosAsync = ref.watch(platosProvider(filter));
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
            tooltip: _isGridView ? 'Vista de lista' : 'Vista de cuadrícula',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFiltersBottomSheet(context, categoriesAsync),
            tooltip: 'Filtros',
          ),
        ],
      ),
      body: Column(
        children: [
          // Offline banner
          const OfflineBanner(),

          // Category filter chips
          categoriesAsync.when(
            data: (categories) => _buildCategoryChips(categories),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          // Promotion filter toggle
          _buildPromotionToggle(),
          // Platos list/grid
          Expanded(
            child: platosAsync.when(
              data: (platos) {
                if (platos.isEmpty) {
                  return EmptyStateWidget(
                    message: _getEmptyMessage(),
                    icon: Icons.restaurant_menu,
                    onAction: _hasActiveFilters()
                        ? () {
                            setState(() {
                              _selectedCategoryId = null;
                              _showOnlyPromotions = false;
                            });
                          }
                        : null,
                    actionText: _hasActiveFilters() ? 'Limpiar filtros' : null,
                  );
                }

                return _isGridView
                    ? _buildGridView(platos)
                    : _buildListView(platos);
              },
              loading: () =>
                  const LoadingIndicator(message: 'Cargando platos...'),
              error: (error, stack) => ErrorDisplayWidget(
                message: 'Error al cargar el catálogo',
                onRetry: () => ref.refresh(platosProvider(filter)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(List<Categoria> categories) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          // "All" chip
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('Todos'),
              selected: _selectedCategoryId == null && !_showOnlyPromotions,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategoryId = null;
                    _showOnlyPromotions = false;
                  });
                }
              },
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: _selectedCategoryId == null && !_showOnlyPromotions
                    ? Colors.white
                    : AppColors.textPrimary,
              ),
            ),
          ),
          // Category chips
          ...categories.map((category) {
            final isSelected = _selectedCategoryId == category.id;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(category.nombre),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedCategoryId = selected ? category.id : null;
                    if (selected) _showOnlyPromotions = false;
                  });
                },
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPromotionToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(
            Icons.local_offer,
            color: _showOnlyPromotions
                ? AppColors.primary
                : AppColors.textLight,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'Solo promociones',
            style: TextStyle(
              color: _showOnlyPromotions
                  ? AppColors.primary
                  : AppColors.textSecondary,
              fontWeight: _showOnlyPromotions
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
          const Spacer(),
          Switch(
            value: _showOnlyPromotions,
            onChanged: (value) {
              setState(() {
                _showOnlyPromotions = value;
                if (value) _selectedCategoryId = null;
              });
            },
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildGridView(List<Plato> platos) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: platos.length,
      itemBuilder: (context, index) {
        return _buildPlatoCard(platos[index]);
      },
    );
  }

  Widget _buildListView(List<Plato> platos) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: platos.length,
      itemBuilder: (context, index) {
        return _buildPlatoListTile(platos[index]);
      },
    );
  }

  Widget _buildPlatoCard(Plato plato) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showPlatoDetail(context, plato.id),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: plato.foto != null
                    ? ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                        child: Image.network(
                          plato.foto!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.restaurant, size: 48),
                          ),
                        ),
                      )
                    : const Center(child: Icon(Icons.restaurant, size: 48)),
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plato.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (plato.promocionActiva != null) ...[
                    Text(
                      'S/ ${plato.precioBase.toStringAsFixed(2)}',
                      style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: AppColors.textLight,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'S/ ${plato.precioFinal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ] else ...[
                    Text(
                      'S/ ${plato.precioBase.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlatoListTile(Plato plato) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showPlatoDetail(context, plato.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: plato.foto != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          plato.foto!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Center(child: Icon(Icons.restaurant)),
                        ),
                      )
                    : const Center(child: Icon(Icons.restaurant)),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plato.nombre,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (plato.descripcion != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        plato.descripcion!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    if (plato.promocionActiva != null) ...[
                      Row(
                        children: [
                          Text(
                            'S/ ${plato.precioBase.toStringAsFixed(2)}',
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.textLight,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'S/ ${plato.precioFinal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      Text(
                        'S/ ${plato.precioBase.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textLight),
            ],
          ),
        ),
      ),
    );
  }

  void _showPlatoDetail(BuildContext context, int platoId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PlatoDetailBottomSheet(platoId: platoId),
    );
  }

  void _showFiltersBottomSheet(
    BuildContext context,
    AsyncValue<List<Categoria>> categoriesAsync,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Filtros',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1),
            // Filters content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Categorías',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  categoriesAsync.when(
                    data: (categories) => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((category) {
                        final isSelected = _selectedCategoryId == category.id;
                        return FilterChip(
                          label: Text(category.nombre),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategoryId = selected
                                  ? category.id
                                  : null;
                              if (selected) _showOnlyPromotions = false;
                            });
                            Navigator.pop(context);
                          },
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        );
                      }).toList(),
                    ),
                    loading: () => const CircularProgressIndicator(),
                    error: (_, __) => const Text('Error al cargar categorías'),
                  ),
                  const SizedBox(height: 24),
                  SwitchListTile(
                    title: const Text('Solo promociones'),
                    value: _showOnlyPromotions,
                    onChanged: (value) {
                      setState(() {
                        _showOnlyPromotions = value;
                        if (value) _selectedCategoryId = null;
                      });
                      Navigator.pop(context);
                    },
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  bool _hasActiveFilters() {
    return _selectedCategoryId != null || _showOnlyPromotions;
  }

  String _getEmptyMessage() {
    if (_showOnlyPromotions) {
      return 'No hay platos en promoción en este momento';
    }
    if (_selectedCategoryId != null) {
      return 'No hay platos disponibles en esta categoría';
    }
    return 'No hay platos disponibles';
  }
}
