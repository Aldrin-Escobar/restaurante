import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/reservation_provider.dart';
import '../../models/reserva.dart';
import '../../widgets/shared/custom_button.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../core/utils/formatters.dart';

/// Bottom Sheet for confirming reservation cancellation
class CancelReservationBottomSheet extends ConsumerStatefulWidget {
  final Reserva reserva;
  final VoidCallback onCancelled;

  const CancelReservationBottomSheet({
    super.key,
    required this.reserva,
    required this.onCancelled,
  });

  @override
  ConsumerState<CancelReservationBottomSheet> createState() =>
      _CancelReservationBottomSheetState();
}

class _CancelReservationBottomSheetState
    extends ConsumerState<CancelReservationBottomSheet> {
  bool _isLoading = false;

  Future<void> _cancelReservation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await ref
          .read(reservationRepositoryProvider)
          .cancelReservation(widget.reserva.id);

      if (!mounted) return;

      // Close bottom sheet
      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reserva cancelada exitosamente'),
          backgroundColor: AppColors.success,
        ),
      );

      // Notify parent
      widget.onCancelled();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cancelar reserva: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Warning icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.error,
                size: 48,
              ),
            ),
            const SizedBox(height: 16),

            // Title
            const Text(
              '¿Cancelar Reserva?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),

            // Message
            const Text(
              'Esta acción no se puede deshacer. Tu reserva será cancelada permanentemente.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Reservation details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildDetailRow(
                    icon: Icons.confirmation_number,
                    label: 'Código',
                    value: widget.reserva.codigoConfirmacion ?? '',
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    icon: Icons.calendar_today,
                    label: 'Fecha',
                    value: Formatters.formatDate(widget.reserva.fechaHora),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    icon: Icons.access_time,
                    label: 'Hora',
                    value: Formatters.formatTime(widget.reserva.fechaHora),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    icon: Icons.people,
                    label: 'Personas',
                    value: '${widget.reserva.numPersonas}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'No, mantener',
                    isOutlined: true,
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Sí, cancelar',
                    backgroundColor: AppColors.error,
                    isLoading: _isLoading,
                    onPressed: _cancelReservation,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
