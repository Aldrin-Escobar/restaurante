import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/kitchen_provider.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';

class ReservationActionBottomSheet extends ConsumerStatefulWidget {
  final dynamic reserva;
  final String newStatus;
  final String actionLabel;

  const ReservationActionBottomSheet({
    super.key,
    required this.reserva,
    required this.newStatus,
    required this.actionLabel,
  });

  @override
  ConsumerState<ReservationActionBottomSheet> createState() =>
      _ReservationActionBottomSheetState();
}

class _ReservationActionBottomSheetState
    extends ConsumerState<ReservationActionBottomSheet> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final isConfirming = widget.newStatus == 'CONFIRMADA';

    return BaseBottomSheet(
      initialChildSize: 0.35,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  isConfirming ? Icons.check_circle : Icons.cancel,
                  color: isConfirming ? AppColors.success : AppColors.error,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.actionLabel,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              isConfirming
                  ? '¿Confirmar que el cliente ha llegado para la reserva #${widget.reserva.id}?'
                  : '¿Marcar como "no se presentó" la reserva #${widget.reserva.id}?',
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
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
                    onPressed: _isLoading ? null : _updateReservationStatus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isConfirming
                          ? AppColors.success
                          : AppColors.error,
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
                        : const Text('Confirmar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateReservationStatus() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await ref
          .read(kitchenRepositoryProvider)
          .updateReservationStatus(
            reservaId: widget.reserva.id,
            estado: widget.newStatus,
          );

      if (mounted) {
        // Invalidate provider to refresh data
        ref.invalidate(todayReservationsProvider);

        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reserva actualizada: ${widget.actionLabel}'),
            backgroundColor: widget.newStatus == 'CONFIRMADA'
                ? AppColors.success
                : AppColors.error,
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
