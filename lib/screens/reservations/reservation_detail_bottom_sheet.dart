import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/reservation_provider.dart';
import '../../models/reserva.dart';
import '../../widgets/shared/custom_button.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../core/utils/formatters.dart';

/// Bottom Sheet showing reservation details with actions
class ReservationDetailBottomSheet extends ConsumerStatefulWidget {
  final Reserva reserva;
  final bool isFuture;

  const ReservationDetailBottomSheet({
    super.key,
    required this.reserva,
    required this.isFuture,
  });

  @override
  ConsumerState<ReservationDetailBottomSheet> createState() =>
      _ReservationDetailBottomSheetState();
}

class _ReservationDetailBottomSheetState
    extends ConsumerState<ReservationDetailBottomSheet> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.8,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Status indicator
              _buildStatusHeader(),
              const SizedBox(height: 20),

              // QR Code
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: QrImageView(
                  data: 'RESERVA-${widget.reserva.id}',
                  version: QrVersions.auto,
                  size: 150,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Reservation ID
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Número de Reserva',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '#${widget.reserva.id}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Reservation details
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
              if (widget.reserva.mesaId != null) ...[
                const SizedBox(height: 12),
                _buildDetailRow(
                  icon: Icons.table_restaurant,
                  label: 'Mesa',
                  value: 'Mesa ${widget.reserva.mesaId}',
                ),
              ],
              if (widget.reserva.notas != null &&
                  widget.reserva.notas!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildDetailRow(
                  icon: Icons.note,
                  label: 'Notas',
                  value: widget.reserva.notas!,
                ),
              ],
              const SizedBox(height: 32),

              // Action buttons for future PENDIENTE reservations
              if (widget.isFuture && widget.reserva.estado == 'PENDIENTE') ...[
                // Confirm button
                CustomButton(
                  text: _isLoading ? 'Confirmando...' : 'Confirmar Reserva',
                  onPressed: _isLoading ? null : _confirmReservation,
                  icon: Icons.check_circle,
                ),
                const SizedBox(height: 12),
                // Cancel button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _cancelReservation,
                    icon: const Icon(Icons.cancel, size: 18),
                    label: const Text('Cancelar Reserva'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ] else if (widget.reserva.estado == 'CONFIRMADA') ...[
                // Already confirmed
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: AppColors.success),
                      SizedBox(width: 8),
                      Text(
                        'Reserva Confirmada',
                        style: TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (widget.isFuture)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _cancelReservation,
                      icon: const Icon(Icons.cancel, size: 18),
                      label: const Text('Cancelar Reserva'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
              ] else if (widget.reserva.estado == 'CANCELADA') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cancel, color: AppColors.error),
                      SizedBox(width: 8),
                      Text(
                        'Reserva Cancelada',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (widget.reserva.estado == 'COMPLETADA') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.done_all, color: AppColors.info),
                      SizedBox(width: 8),
                      Text(
                        'Reserva Completada',
                        style: TextStyle(
                          color: AppColors.info,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Close button
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
    Color color;
    String label;
    IconData icon;

    switch (widget.reserva.estado) {
      case 'PENDIENTE':
        color = AppColors.warning;
        label = 'Pendiente de Confirmación';
        icon = Icons.schedule;
        break;
      case 'CONFIRMADA':
        color = AppColors.success;
        label = 'Reserva Confirmada';
        icon = Icons.check_circle;
        break;
      case 'CANCELADA':
        color = AppColors.error;
        label = 'Reserva Cancelada';
        icon = Icons.cancel;
        break;
      case 'COMPLETADA':
        color = AppColors.info;
        label = 'Reserva Completada';
        icon = Icons.done_all;
        break;
      default:
        color = AppColors.textSecondary;
        label = widget.reserva.estado;
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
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
        Icon(icon, size: 20, color: AppColors.textSecondary),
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

  Future<void> _confirmReservation() async {
    setState(() => _isLoading = true);

    try {
      final repository = ref.read(reservationRepositoryProvider);
      await repository.confirmReservation(widget.reserva.id);

      // Refresh reservations list
      final currentUser = ref.read(currentUserProvider);
      if (currentUser != null) {
        ref.invalidate(userReservationsProvider(currentUser.id));
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Reserva confirmada exitosamente!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al confirmar: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _cancelReservation() async {
    // Show confirmation dialog first
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar Reserva'),
        content: const Text(
          '¿Estás seguro de que quieres cancelar esta reserva?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(reservationRepositoryProvider);
      await repository.cancelReservation(widget.reserva.id);

      // Refresh reservations list
      final currentUser = ref.read(currentUserProvider);
      if (currentUser != null) {
        ref.invalidate(userReservationsProvider(currentUser.id));
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reserva cancelada'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cancelar: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
