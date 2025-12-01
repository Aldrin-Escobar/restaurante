import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/admin_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../repositories/admin_repository.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../widgets/shared/custom_text_field.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';

/// Admin screen for managing stock of ingredients
/// Validates: Requirements 11.1, 11.2, 11.3, 11.4, 11.5
class StockManagementScreen extends ConsumerStatefulWidget {
  const StockManagementScreen({super.key});

  @override
  ConsumerState<StockManagementScreen> createState() =>
      _StockManagementScreenState();
}

class _StockManagementScreenState extends ConsumerState<StockManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final stockAsync = ref.watch(stockProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Stock'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: stockAsync.when(
        data: (stockItems) => _buildStockList(stockItems),
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, stack) => Center(
          child: ErrorDisplayWidget(
            message: error.toString(),
            onRetry: () {
              ref.invalidate(stockProvider);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStockList(List<StockIngredienteWithDetails> stockItems) {
    if (stockItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 80,
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              const Text(
                'No hay ingredientes con stock registrado',
                style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Para gestionar el stock, primero debes:\n'
                '1. Crear ingredientes en "Gestión de Ingredientes"\n'
                '2. Los ingredientes aparecerán aquí automáticamente',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/admin/ingredients');
                },
                icon: const Icon(Icons.add),
                label: const Text('Ir a Gestión de Ingredientes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: stockItems.length,
      itemBuilder: (context, index) {
        final item = stockItems[index];
        return _buildStockCard(item);
      },
    );
  }

  Widget _buildStockCard(StockIngredienteWithDetails item) {
    final isLowStock = item.isLowStock;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isLowStock ? Colors.red.shade50 : null,
      child: ListTile(
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: isLowStock
                ? Colors.red.shade100
                : AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isLowStock ? Icons.warning : Icons.inventory_2,
            color: isLowStock ? Colors.red : AppColors.primary,
            size: 30,
          ),
        ),
        title: Text(
          item.ingrediente.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Cantidad actual: ${item.stock.cantidadActual.toStringAsFixed(2)} ${item.ingrediente.unidadMedida}',
              style: TextStyle(
                color: isLowStock
                    ? Colors.red.shade700
                    : AppColors.textSecondary,
                fontWeight: isLowStock ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            Text(
              'Stock mínimo: ${item.stock.stockMinimo.toStringAsFixed(2)} ${item.ingrediente.unidadMedida}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (isLowStock)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '⚠️ STOCK BAJO',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => _showStockAdjustmentBottomSheet(context, item),
        ),
      ),
    );
  }

  void _showStockAdjustmentBottomSheet(
    BuildContext context,
    StockIngredienteWithDetails item,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: _StockAdjustmentBottomSheet(item: item),
      ),
    );
  }
}

/// Bottom sheet for adjusting stock (entry/exit)
class _StockAdjustmentBottomSheet extends ConsumerStatefulWidget {
  final StockIngredienteWithDetails item;

  const _StockAdjustmentBottomSheet({required this.item});

  @override
  ConsumerState<_StockAdjustmentBottomSheet> createState() =>
      _StockAdjustmentBottomSheetState();
}

class _StockAdjustmentBottomSheetState
    extends ConsumerState<_StockAdjustmentBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController();
  String _adjustmentType = 'ENTRADA'; // ENTRADA or SALIDA
  bool _isLoading = false;

  @override
  void dispose() {
    _cantidadController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Ajustar Stock',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.item.ingrediente.nombre,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Stock actual: ${widget.item.stock.cantidadActual.toStringAsFixed(2)} ${widget.item.ingrediente.unidadMedida}',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),

              // Adjustment type selector
              const Text(
                'Tipo de ajuste',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildTypeButton(
                      'ENTRADA',
                      Icons.add_circle,
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTypeButton(
                      'SALIDA',
                      Icons.remove_circle,
                      Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Quantity input
              CustomTextField(
                controller: _cantidadController,
                label: 'Cantidad',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingrese la cantidad';
                  }
                  final cantidad = double.tryParse(value);
                  if (cantidad == null || cantidad <= 0) {
                    return 'Ingrese una cantidad válida';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: AppColors.divider),
                      ),
                      child: const Text(
                        'Cancelar',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleAdjustStock,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text('Guardar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeButton(String type, IconData icon, Color color) {
    final isSelected = _adjustmentType == type;

    return OutlinedButton.icon(
      onPressed: () {
        setState(() {
          _adjustmentType = type;
        });
      },
      icon: Icon(icon, color: isSelected ? color : AppColors.textSecondary),
      label: Text(
        type,
        style: TextStyle(
          color: isSelected ? color : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        side: BorderSide(
          color: isSelected ? color : AppColors.divider,
          width: isSelected ? 2 : 1,
        ),
        backgroundColor: isSelected ? color.withValues(alpha: 0.1) : null,
      ),
    );
  }

  Future<void> _handleAdjustStock() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final cantidad = double.parse(_cantidadController.text);
      final adjustmentAmount = _adjustmentType == 'ENTRADA'
          ? cantidad
          : -cantidad;

      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) {
        throw Exception('Usuario no autenticado');
      }

      await ref
          .read(adminRepositoryProvider)
          .adjustStock(
            widget.item.stock.ingredienteId,
            adjustmentAmount,
            currentUser.id,
          );

      // Refresh stock list
      ref.invalidate(stockProvider);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stock actualizado correctamente'),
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
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
