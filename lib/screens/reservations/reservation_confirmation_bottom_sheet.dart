import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../models/reserva.dart';
import '../../widgets/shared/custom_button.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../core/utils/formatters.dart';

/// Bottom Sheet showing reservation confirmation with QR code
class ReservationConfirmationBottomSheet extends StatelessWidget {
  final Reserva reserva;

  const ReservationConfirmationBottomSheet({super.key, required this.reserva});

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.75,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Success icon
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 40,
                ),
              ),
              const SizedBox(height: 12),

              // Title
              const Text(
                '¡Reserva Confirmada!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle
              const Text(
                'Tu mesa ha sido reservada exitosamente',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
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
                  data: 'RESERVA-${reserva.id}',
                  version: QrVersions.auto,
                  size: 180,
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
                      '#${reserva.id}',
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
                value: Formatters.formatDate(reserva.fechaHora),
              ),
              const SizedBox(height: 12),
              _buildDetailRow(
                icon: Icons.access_time,
                label: 'Hora',
                value: Formatters.formatTime(reserva.fechaHora),
              ),
              const SizedBox(height: 12),
              _buildDetailRow(
                icon: Icons.people,
                label: 'Personas',
                value: '${reserva.numPersonas}',
              ),
              const SizedBox(height: 24),

              // Close button
              CustomButton(
                text: 'Ver mis reservas',
                onPressed: () {
                  // Close this bottom sheet and go back to home
                  Navigator.pop(context);
                },
              ),
            ],
          ),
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
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
