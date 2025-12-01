import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/kitchen_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';

class UpdateStatusBottomSheet extends ConsumerStatefulWidget {
  final dynamic pedido;

  const UpdateStatusBottomSheet({super.key, required this.pedido});

  @override
  ConsumerState<UpdateStatusBottomSheet> createState() =>
      _UpdateStatusBottomSheetState();
}

class _UpdateStatusBottomSheetState
    extends ConsumerState<UpdateStatusBottomSheet> {
  String? _selectedStatus;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.pedido.estado;
  }

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Actualizar estado - Pedido #${widget.pedido.id}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              'Selecciona el nuevo estado:',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            _buildStatusOption(
              'PENDIENTE',
              'Pendiente',
              Icons.schedule,
              AppColors.warning,
            ),
            const SizedBox(height: 12),
            _buildStatusOption(
              'EN_PREPARACION',
              'En Preparación',
              Icons.restaurant,
              AppColors.info,
            ),
            const SizedBox(height: 12),
            _buildStatusOption(
              'LISTO',
              'Listo',
              Icons.check_circle,
              AppColors.success,
            ),
            const SizedBox(height: 12),
            _buildStatusOption(
              'ENTREGADO',
              'Entregado',
              Icons.done_all,
              AppColors.success,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.pop(context);
                          },
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        _isLoading || _selectedStatus == widget.pedido.estado
                        ? null
                        : _updateStatus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text('Actualizar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusOption(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    final isSelected = _selectedStatus == value;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedStatus = value;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.1)
              : AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? color : AppColors.textSecondary),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? color : AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            if (isSelected) Icon(Icons.check_circle, color: color),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus() async {
    if (_selectedStatus == null) return;

    final user = ref.read(currentUserProvider);
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: Usuario no autenticado'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ref
          .read(kitchenRepositoryProvider)
          .updatePedidoStatus(
            pedidoId: widget.pedido.id,
            estado: _selectedStatus!,
            userId: user.id,
          );

      if (mounted) {
        // Invalidate providers to refresh data
        ref.invalidate(activePedidosProvider);
        if (_selectedStatus != null) {
          ref.invalidate(pedidosByStatusProvider(_selectedStatus!));
        }

        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Estado actualizado a $_selectedStatus'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar: ${e.toString()}'),
            backgroundColor: AppColors.error,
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
