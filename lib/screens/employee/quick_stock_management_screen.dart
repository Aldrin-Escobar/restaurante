import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/employee_provider.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';
import '../../widgets/shared/bottom_sheets/confirmation_bottom_sheet.dart';

/// Employee screen for quick stock management
/// Allows marking platos and ingredients as unavailable/available
/// Validates: Requirements 14.1, 14.2, 14.3, 14.4, 14.5
class QuickStockManagementScreen extends ConsumerStatefulWidget {
  const QuickStockManagementScreen({super.key});

  @override
  ConsumerState<QuickStockManagementScreen> createState() =>
      _QuickStockManagementScreenState();
}

class _QuickStockManagementScreenState
    extends ConsumerState<QuickStockManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión Rápida de Stock'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Platos', icon: Icon(Icons.restaurant_menu)),
            Tab(text: 'Ingredientes', icon: Icon(Icons.inventory_2)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildPlatosTab(), _buildIngredientesTab()],
      ),
    );
  }

  Widget _buildPlatosTab() {
    final platosAsync = ref.watch(platosForStockManagementProvider);

    return platosAsync.when(
      data: (platos) => _buildPlatosList(platos),
      loading: () => const Center(child: LoadingIndicator()),
      error: (error, stack) => Center(
        child: ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(platosForStockManagementProvider);
          },
        ),
      ),
    );
  }

  Widget _buildIngredientesTab() {
    final ingredientsAsync = ref.watch(ingredientsForStockManagementProvider);

    return ingredientsAsync.when(
      data: (ingredients) => _buildIngredientsList(ingredients),
      loading: () => const Center(child: LoadingIndicator()),
      error: (error, stack) => Center(
        child: ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(ingredientsForStockManagementProvider);
          },
        ),
      ),
    );
  }

  Widget _buildPlatosList(List<Map<String, dynamic>> platos) {
    if (platos.isEmpty) {
      return const Center(
        child: Text(
          'No hay platos registrados',
          style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: platos.length,
      itemBuilder: (context, index) {
        final plato = platos[index];
        return _buildPlatoCard(plato);
      },
    );
  }

  Widget _buildIngredientsList(List<Map<String, dynamic>> ingredients) {
    if (ingredients.isEmpty) {
      return const Center(
        child: Text(
          'No hay ingredientes registrados',
          style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ingredients.length,
      itemBuilder: (context, index) {
        final ingredient = ingredients[index];
        return _buildIngredientCard(ingredient);
      },
    );
  }

  Widget _buildPlatoCard(Map<String, dynamic> plato) {
    final platoId = plato['id'] as int;
    final nombre = plato['nombre'] as String;
    final esActivo = plato['es_activo'] as bool;
    final categoria = plato['categorias_plato'] as Map<String, dynamic>;
    final categoriaNombre = categoria['nombre'] as String;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: esActivo ? null : Colors.grey.shade100,
      child: ListTile(
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: esActivo
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.restaurant,
            color: esActivo ? AppColors.primary : Colors.grey,
            size: 30,
          ),
        ),
        title: Text(
          nombre,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: esActivo ? AppColors.textPrimary : Colors.grey,
            decoration: esActivo ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              categoriaNombre,
              style: TextStyle(
                color: esActivo ? AppColors.textSecondary : Colors.grey,
              ),
            ),
            if (!esActivo)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'NO DISPONIBLE',
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
          ],
        ),
        trailing: Switch(
          value: esActivo,
          onChanged: (value) => _handlePlatoToggle(platoId, nombre, value),
          activeTrackColor: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildIngredientCard(Map<String, dynamic> ingredient) {
    final ingredienteData = ingredient['ingredientes'] as Map<String, dynamic>;
    final ingredienteId = ingredienteData['id'] as int;
    final nombre = ingredienteData['nombre'] as String;
    final unidadMedida = ingredienteData['unidad_medida'] as String;
    final cantidadActual = (ingredient['cantidad_actual'] as num).toDouble();
    final stockMinimo = (ingredient['stock_minimo'] as num).toDouble();
    final isAvailable = cantidadActual > 0;
    final isLowStock = cantidadActual <= stockMinimo && cantidadActual > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: !isAvailable
          ? Colors.grey.shade100
          : isLowStock
          ? Colors.orange.shade50
          : null,
      child: ListTile(
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: !isAvailable
                ? Colors.grey.shade300
                : isLowStock
                ? Colors.orange.shade100
                : AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isLowStock ? Icons.warning : Icons.inventory_2,
            color: !isAvailable
                ? Colors.grey
                : isLowStock
                ? Colors.orange
                : AppColors.primary,
            size: 30,
          ),
        ),
        title: Text(
          nombre,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isAvailable ? AppColors.textPrimary : Colors.grey,
            decoration: isAvailable ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Stock: ${cantidadActual.toStringAsFixed(2)} $unidadMedida',
              style: TextStyle(
                color: !isAvailable
                    ? Colors.grey
                    : isLowStock
                    ? Colors.orange.shade700
                    : AppColors.textSecondary,
                fontWeight: isLowStock ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (!isAvailable)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'AGOTADO',
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            if (isLowStock)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'STOCK BAJO',
                    style: TextStyle(
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
          ],
        ),
        trailing: Switch(
          value: isAvailable,
          onChanged: (value) =>
              _handleIngredientToggle(ingredienteId, nombre, value),
          activeTrackColor: AppColors.primary,
        ),
      ),
    );
  }

  void _handlePlatoToggle(int platoId, String nombre, bool newValue) {
    if (newValue) {
      // Restore availability
      _showConfirmationBottomSheet(
        context: context,
        title: 'Restaurar disponibilidad',
        message: '¿Desea marcar "$nombre" como disponible nuevamente?',
        confirmText: 'Restaurar',
        onConfirm: () async {
          try {
            await ref
                .read(employeeRepositoryProvider)
                .restorePlatoAvailability(platoId);

            // Refresh list
            ref.invalidate(platosForStockManagementProvider);

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Plato marcado como disponible'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: ${e.toString()}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      );
    } else {
      // Mark as unavailable
      _showConfirmationBottomSheet(
        context: context,
        title: 'Marcar como agotado',
        message:
            '¿Desea marcar "$nombre" como no disponible? Se ocultará del catálogo.',
        confirmText: 'Marcar agotado',
        isDestructive: true,
        onConfirm: () async {
          try {
            await ref
                .read(employeeRepositoryProvider)
                .markPlatoUnavailable(platoId);

            // Refresh list
            ref.invalidate(platosForStockManagementProvider);

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Plato marcado como no disponible'),
                  backgroundColor: Colors.orange,
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: ${e.toString()}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      );
    }
  }

  void _handleIngredientToggle(
    int ingredienteId,
    String nombre,
    bool newValue,
  ) {
    if (!newValue) {
      // Mark as unavailable (set stock to 0)
      _showConfirmationBottomSheet(
        context: context,
        title: 'Marcar como agotado',
        message:
            '¿Desea marcar "$nombre" como agotado? El stock se establecerá en 0.',
        confirmText: 'Marcar agotado',
        isDestructive: true,
        onConfirm: () async {
          try {
            await ref
                .read(employeeRepositoryProvider)
                .markIngredientUnavailable(ingredienteId);

            // Refresh list
            ref.invalidate(ingredientsForStockManagementProvider);

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ingrediente marcado como agotado'),
                  backgroundColor: Colors.orange,
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: ${e.toString()}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
      );
    } else {
      // Cannot restore ingredient availability from this screen
      // Show message to use admin stock management
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Para restaurar stock de ingredientes, use la pantalla de gestión de stock del administrador',
          ),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  void _showConfirmationBottomSheet({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmText,
    required VoidCallback onConfirm,
    bool isDestructive = false,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ConfirmationBottomSheet(
        title: title,
        message: message,
        confirmButtonText: confirmText,
        cancelButtonText: 'Cancelar',
        onConfirm: onConfirm,
        confirmButtonColor: isDestructive ? Colors.red : null,
      ),
    );
  }
}
