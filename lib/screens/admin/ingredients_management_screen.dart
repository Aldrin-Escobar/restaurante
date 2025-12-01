import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/admin_provider.dart';
import '../../core/providers/supabase_provider.dart';
import '../../models/stock_ingrediente.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../widgets/shared/bottom_sheets/confirmation_bottom_sheet.dart';
import '../../widgets/shared/custom_button.dart';
import '../../widgets/shared/custom_text_field.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';

/// Admin screen for managing ingredients with stock (unified)
class IngredientsManagementScreen extends ConsumerStatefulWidget {
  const IngredientsManagementScreen({super.key});

  @override
  ConsumerState<IngredientsManagementScreen> createState() =>
      _IngredientsManagementScreenState();
}

class _IngredientsManagementScreenState
    extends ConsumerState<IngredientsManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final ingredientesAsync = ref.watch(ingredientesConStockProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Ingredientes'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ingredientesAsync.when(
        data: (ingredientes) => _buildIngredientesList(ingredientes),
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, stack) => Center(
          child: ErrorDisplayWidget(
            message: error.toString(),
            onRetry: () => ref.invalidate(ingredientesConStockProvider),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showIngredienteForm(context, null),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Ingrediente'),
      ),
    );
  }

  Widget _buildIngredientesList(List<IngredienteConStock> ingredientes) {
    if (ingredientes.isEmpty) {
      return Center(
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
              'No hay ingredientes registrados',
              style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Toca el botón + para agregar uno',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    // Separar en stock bajo y normal
    final lowStock = ingredientes.where((i) => i.isLowStock).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Alerta de stock bajo si hay
        if (lowStock.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.warning, color: Colors.red.shade700),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${lowStock.length} ingrediente(s) con stock bajo',
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        // Lista de ingredientes
        ...ingredientes.map((item) => _buildIngredienteCard(item)),
      ],
    );
  }

  Widget _buildIngredienteCard(IngredienteConStock item) {
    final isLowStock = item.isLowStock;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isLowStock ? Colors.red.shade50 : null,
      child: InkWell(
        onTap: () => _showIngredienteForm(context, item),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con nombre y menú
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isLowStock
                          ? Colors.red.shade100
                          : AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isLowStock ? Icons.warning : Icons.inventory_2,
                      color: isLowStock ? Colors.red : AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.nombre,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Costo: S/ ${item.costoUnitario.toStringAsFixed(2)} / ${item.unidadMedida}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _showIngredienteForm(context, item);
                          break;
                        case 'adjust':
                          _showAdjustStockDialog(context, item);
                          break;
                        case 'delete':
                          _showDeleteConfirmation(context, item);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Editar'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'adjust',
                        child: Row(
                          children: [
                            Icon(
                              Icons.add_circle,
                              size: 20,
                              color: AppColors.success,
                            ),
                            SizedBox(width: 8),
                            Text('Ajustar Stock'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete,
                              size: 20,
                              color: AppColors.error,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Eliminar',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Stock info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isLowStock ? Colors.red.shade100 : AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStockInfo(
                      'Stock Actual',
                      '${item.cantidadActual.toStringAsFixed(1)} ${item.unidadMedida}',
                      isLowStock ? Colors.red.shade700 : AppColors.textPrimary,
                    ),
                    Container(width: 1, height: 40, color: AppColors.border),
                    _buildStockInfo(
                      'Stock Mínimo',
                      '${item.stockMinimo.toStringAsFixed(1)} ${item.unidadMedida}',
                      AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
              if (isLowStock) ...[
                const SizedBox(height: 8),
                Text(
                  '⚠️ STOCK BAJO - Necesita reabastecimiento',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStockInfo(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  void _showIngredienteForm(BuildContext context, IngredienteConStock? item) {
    showAppBottomSheet(
      context: context,
      initialChildSize: 0.75,
      maxChildSize: 0.9,
      child: _IngredienteFormBottomSheet(item: item),
    );
  }

  void _showAdjustStockDialog(BuildContext context, IngredienteConStock item) {
    showAppBottomSheet(
      context: context,
      initialChildSize: 0.5,
      maxChildSize: 0.7,
      child: _AdjustStockBottomSheet(item: item),
    );
  }

  void _showDeleteConfirmation(BuildContext context, IngredienteConStock item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ConfirmationBottomSheet(
        title: 'Eliminar Ingrediente',
        message:
            '¿Estás seguro de eliminar "${item.nombre}"? Esta acción no se puede deshacer.',
        confirmButtonText: 'Eliminar',
        cancelButtonText: 'Cancelar',
        confirmButtonColor: AppColors.error,
        icon: Icons.delete_forever,
        onConfirm: () async {
          try {
            final supabase = ref.read(supabaseServiceProvider);

            // Delete stock first (if exists)
            if (item.stockId != null) {
              await supabase.client
                  .from('stock_ingrediente')
                  .delete()
                  .eq('ingrediente_id', item.ingredienteId);
            }

            // Then delete ingrediente
            await supabase.client
                .from('ingredientes')
                .delete()
                .eq('id', item.ingredienteId);

            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ingrediente eliminado'),
                  backgroundColor: AppColors.success,
                ),
              );
              ref.invalidate(ingredientesConStockProvider);
            }
          } catch (e) {
            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error: $e'),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          }
        },
      ),
    );
  }
}

/// Bottom sheet for creating/editing ingrediente with stock
class _IngredienteFormBottomSheet extends ConsumerStatefulWidget {
  final IngredienteConStock? item;

  const _IngredienteFormBottomSheet({this.item});

  @override
  ConsumerState<_IngredienteFormBottomSheet> createState() =>
      _IngredienteFormBottomSheetState();
}

class _IngredienteFormBottomSheetState
    extends ConsumerState<_IngredienteFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _costoController;
  late TextEditingController _stockActualController;
  late TextEditingController _stockMinimoController;
  String _unidadMedida = 'kg';
  bool _isLoading = false;

  final List<String> _unidades = [
    'kg',
    'g',
    'litro',
    'ml',
    'unidad',
    'docena',
    'libra',
  ];

  bool get isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.item?.nombre ?? '');
    _costoController = TextEditingController(
      text: widget.item?.costoUnitario.toStringAsFixed(2) ?? '',
    );
    _stockActualController = TextEditingController(
      text: widget.item?.cantidadActual.toStringAsFixed(1) ?? '0',
    );
    _stockMinimoController = TextEditingController(
      text: widget.item?.stockMinimo.toStringAsFixed(1) ?? '10',
    );
    _unidadMedida = widget.item?.unidadMedida ?? 'kg';
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _costoController.dispose();
    _stockActualController.dispose();
    _stockMinimoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Editar Ingrediente' : 'Nuevo Ingrediente',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Sección: Información básica
              _buildSectionTitle('Información del Ingrediente'),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _nombreController,
                label: 'Nombre',
                hint: 'Ej: Pescado fresco',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _unidadMedida,
                      decoration: const InputDecoration(
                        labelText: 'Unidad',
                        border: OutlineInputBorder(),
                      ),
                      items: _unidades.map((unidad) {
                        return DropdownMenuItem(
                          value: unidad,
                          child: Text(unidad),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _unidadMedida = value!);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _costoController,
                      label: 'Costo (S/)',
                      hint: '0.00',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Requerido';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Sección: Stock
              _buildSectionTitle('Control de Stock'),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _stockActualController,
                      label: 'Stock Actual',
                      hint: '0',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Requerido';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _stockMinimoController,
                      label: 'Stock Mínimo',
                      hint: '10',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Requerido';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Inválido';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              Text(
                'Se alertará cuando el stock actual sea menor o igual al mínimo',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),

              const SizedBox(height: 32),

              if (_isLoading)
                const Center(child: LoadingIndicator())
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: isEditing ? 'Guardar' : 'Crear',
                        onPressed: _saveIngrediente,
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

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Future<void> _saveIngrediente() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final supabase = ref.read(supabaseServiceProvider);

      final ingredienteData = {
        'nombre': _nombreController.text.trim(),
        'unidad_medida': _unidadMedida,
        'costo_unitario': double.parse(_costoController.text),
      };

      final stockActual = double.parse(_stockActualController.text);
      final stockMinimo = double.parse(_stockMinimoController.text);

      if (isEditing) {
        // Actualizar ingrediente
        await supabase.update(
          'ingredientes',
          ingredienteData,
          filters: {'id': widget.item!.ingredienteId},
        );

        // Actualizar o crear stock
        if (widget.item!.stockId != null) {
          await supabase.update(
            'stock_ingrediente',
            {'cantidad_actual': stockActual, 'stock_minimo': stockMinimo},
            filters: {'id': widget.item!.stockId},
          );
        } else {
          await supabase.insert('stock_ingrediente', {
            'ingrediente_id': widget.item!.ingredienteId,
            'cantidad_actual': stockActual,
            'stock_minimo': stockMinimo,
          });
        }

        debugPrint('✅ Ingrediente actualizado');
      } else {
        // Crear nuevo ingrediente
        final newIngrediente = await supabase.insert(
          'ingredientes',
          ingredienteData,
        );

        // Crear registro de stock
        await supabase.insert('stock_ingrediente', {
          'ingrediente_id': newIngrediente['id'],
          'cantidad_actual': stockActual,
          'stock_minimo': stockMinimo,
        });

        debugPrint('✅ Ingrediente creado con stock inicial');
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing ? 'Ingrediente actualizado' : 'Ingrediente creado',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        ref.invalidate(ingredientesConStockProvider);
      }
    } catch (e) {
      debugPrint('🔴 Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

/// Bottom sheet for quick stock adjustment
class _AdjustStockBottomSheet extends ConsumerStatefulWidget {
  final IngredienteConStock item;

  const _AdjustStockBottomSheet({required this.item});

  @override
  ConsumerState<_AdjustStockBottomSheet> createState() =>
      _AdjustStockBottomSheetState();
}

class _AdjustStockBottomSheetState
    extends ConsumerState<_AdjustStockBottomSheet> {
  final _cantidadController = TextEditingController();
  String _tipo = 'ENTRADA';
  bool _isLoading = false;

  @override
  void dispose() {
    _cantidadController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Ajustar Stock',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            widget.item.nombre,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Stock actual: ${widget.item.cantidadActual.toStringAsFixed(1)} ${widget.item.unidadMedida}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          // Tipo de ajuste
          Row(
            children: [
              Expanded(
                child: _buildTypeButton(
                  'ENTRADA',
                  Icons.add_circle,
                  AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTypeButton(
                  'SALIDA',
                  Icons.remove_circle,
                  AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          CustomTextField(
            controller: _cantidadController,
            label: 'Cantidad',
            hint: '0',
            keyboardType: TextInputType.number,
          ),

          const SizedBox(height: 24),

          if (_isLoading)
            const Center(child: LoadingIndicator())
          else
            CustomButton(text: 'Aplicar Ajuste', onPressed: _adjustStock),
        ],
      ),
    );
  }

  Widget _buildTypeButton(String tipo, IconData icon, Color color) {
    final isSelected = _tipo == tipo;
    return InkWell(
      onTap: () => setState(() => _tipo = tipo),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : AppColors.textSecondary),
            const SizedBox(height: 4),
            Text(
              tipo,
              style: TextStyle(
                color: isSelected ? color : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _adjustStock() async {
    final cantidad = double.tryParse(_cantidadController.text);
    if (cantidad == null || cantidad <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa una cantidad válida'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final supabase = ref.read(supabaseServiceProvider);

      final ajuste = _tipo == 'ENTRADA' ? cantidad : -cantidad;
      final nuevaCantidad = widget.item.cantidadActual + ajuste;

      if (nuevaCantidad < 0) {
        throw Exception('El stock no puede ser negativo');
      }

      if (widget.item.stockId != null) {
        await supabase.update(
          'stock_ingrediente',
          {'cantidad_actual': nuevaCantidad},
          filters: {'id': widget.item.stockId},
        );
      } else {
        await supabase.insert('stock_ingrediente', {
          'ingrediente_id': widget.item.ingredienteId,
          'cantidad_actual': nuevaCantidad,
          'stock_minimo': widget.item.stockMinimo,
        });
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${_tipo == 'ENTRADA' ? '+' : '-'}$cantidad ${widget.item.unidadMedida} aplicado',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        ref.invalidate(ingredientesConStockProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
