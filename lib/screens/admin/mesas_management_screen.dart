import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/mesa_provider.dart';
import '../../models/mesa.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart' as app_error;

class MesasManagementScreen extends ConsumerStatefulWidget {
  const MesasManagementScreen({super.key});

  @override
  ConsumerState<MesasManagementScreen> createState() =>
      _MesasManagementScreenState();
}

class _MesasManagementScreenState extends ConsumerState<MesasManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final mesasAsync = ref.watch(allMesasProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Mesas'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMesaDialog(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: mesasAsync.when(
        data: (mesas) {
          if (mesas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.table_restaurant_outlined,
                    size: 80,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay mesas registradas',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Toca + para agregar una mesa',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: mesas.length,
            itemBuilder: (context, index) {
              final mesa = mesas[index];
              return _buildMesaCard(mesa);
            },
          );
        },
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, stack) => app_error.ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(allMesasProvider),
        ),
      ),
    );
  }

  Widget _buildMesaCard(Mesa mesa) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: mesa.esActiva
                ? AppColors.primary.withOpacity(0.1)
                : AppColors.textSecondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.table_restaurant,
            color: mesa.esActiva ? AppColors.primary : AppColors.textSecondary,
            size: 28,
          ),
        ),
        title: Text(
          'Mesa ${mesa.numero}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: mesa.esActiva
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
        ),
        subtitle: Text(
          '${mesa.capacidad} personas',
          style: TextStyle(
            color: mesa.esActiva
                ? AppColors.textSecondary
                : AppColors.textSecondary.withOpacity(0.6),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Active/Inactive badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: mesa.esActiva
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                mesa.esActiva ? 'Activa' : 'Inactiva',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mesa.esActiva ? AppColors.success : AppColors.error,
                ),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              onSelected: (value) => _handleMenuAction(value, mesa),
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
                PopupMenuItem(
                  value: 'toggle',
                  child: Row(
                    children: [
                      Icon(
                        mesa.esActiva ? Icons.visibility_off : Icons.visibility,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(mesa.esActiva ? 'Desactivar' : 'Activar'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: AppColors.error),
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
      ),
    );
  }

  void _handleMenuAction(String action, Mesa mesa) {
    switch (action) {
      case 'edit':
        _showMesaDialog(context, mesa: mesa);
        break;
      case 'toggle':
        _toggleMesaActive(mesa);
        break;
      case 'delete':
        _confirmDeleteMesa(mesa);
        break;
    }
  }

  Future<void> _showMesaDialog(BuildContext context, {Mesa? mesa}) async {
    final isEditing = mesa != null;
    final numeroController = TextEditingController(text: mesa?.numero ?? '');
    final capacidadController = TextEditingController(
      text: mesa?.capacidad.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Editar Mesa' : 'Nueva Mesa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: numeroController,
                decoration: const InputDecoration(
                  labelText: 'Número de mesa',
                  hintText: 'Ej: 1, A1, VIP1...',
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: capacidadController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Capacidad',
                  hintText: 'Número de personas',
                  prefixIcon: Icon(Icons.people),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final numero = numeroController.text.trim();
                final capacidad = int.tryParse(capacidadController.text.trim());

                if (numero.isEmpty || capacidad == null || capacidad <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Por favor completa todos los campos'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                Navigator.pop(context);

                try {
                  final repository = ref.read(mesaRepositoryProvider);
                  if (isEditing) {
                    await repository.updateMesa(
                      id: mesa.id,
                      numero: numero,
                      capacidad: capacidad,
                    );
                  } else {
                    await repository.createMesa(
                      numero: numero,
                      capacidad: capacidad,
                    );
                  }
                  ref.invalidate(allMesasProvider);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isEditing
                              ? 'Mesa actualizada correctamente'
                              : 'Mesa creada correctamente',
                        ),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: ${e.toString()}'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(isEditing ? 'Guardar' : 'Crear'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _toggleMesaActive(Mesa mesa) async {
    try {
      final repository = ref.read(mesaRepositoryProvider);
      await repository.toggleMesaActive(mesa.id, !mesa.esActiva);
      ref.invalidate(allMesasProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mesa.esActiva ? 'Mesa desactivada' : 'Mesa activada'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _confirmDeleteMesa(Mesa mesa) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Mesa'),
        content: Text(
          '¿Estás seguro de eliminar la Mesa ${mesa.numero}?\n\n'
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final repository = ref.read(mesaRepositoryProvider);
        await repository.deleteMesa(mesa.id);
        ref.invalidate(allMesasProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mesa eliminada correctamente'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}
