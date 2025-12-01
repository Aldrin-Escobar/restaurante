import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/kitchen_provider.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';
import '../../widgets/shared/empty_state_widget.dart';
import 'reservation_action_bottom_sheet.dart';

class TodayReservationsScreen extends ConsumerWidget {
  const TodayReservationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservationsAsync = ref.watch(todayReservationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservas de Hoy'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: reservationsAsync.when(
        data: (reservations) {
          if (reservations.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.event_available,
              message: 'No hay reservas para hoy\nLas reservas aparecerán aquí',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(todayReservationsProvider);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reservations.length,
              itemBuilder: (context, index) {
                final reserva = reservations[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.restaurant_menu,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Reserva #${reserva.id}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      _formatTime(reserva.fechaHora),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            _buildStatusChip(reserva.estado),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          Icons.people,
                          'Personas',
                          '${reserva.numPersonas ?? 0}',
                        ),
                        const SizedBox(height: 8),
                        if (reserva.mesaId != null)
                          _buildInfoRow(
                            Icons.table_restaurant,
                            'Mesa',
                            '#${reserva.mesaId}',
                          ),
                        if (reserva.notas != null &&
                            reserva.notas!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.note,
                                      size: 16,
                                      color: AppColors.warning,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Notas:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.warning,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  reserva.notas!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (reserva.estado == 'PENDIENTE') ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    _showReservationAction(
                                      context,
                                      ref,
                                      reserva,
                                      'CANCELADA',
                                      'No se presentó',
                                    );
                                  },
                                  icon: const Icon(Icons.close, size: 18),
                                  label: const Text('No se presentó'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.error,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    _showReservationAction(
                                      context,
                                      ref,
                                      reserva,
                                      'CONFIRMADA',
                                      'Cliente llegó',
                                    );
                                  },
                                  icon: const Icon(Icons.check, size: 18),
                                  label: const Text('Cliente llegó'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.success,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const LoadingIndicator(),
        error: (error, stack) => ErrorDisplayWidget(message: error.toString()),
      ),
    );
  }

  Widget _buildStatusChip(String estado) {
    Color color;
    String label;

    switch (estado) {
      case 'PENDIENTE':
        color = AppColors.warning;
        label = 'Pendiente';
        break;
      case 'CONFIRMADA':
        color = AppColors.success;
        label = 'Confirmada';
        break;
      case 'CANCELADA':
        color = AppColors.error;
        label = 'Cancelada';
        break;
      case 'COMPLETADA':
        color = AppColors.info;
        label = 'Completada';
        break;
      default:
        color = AppColors.textSecondary;
        label = estado;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  void _showReservationAction(
    BuildContext context,
    WidgetRef ref,
    dynamic reserva,
    String newStatus,
    String actionLabel,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReservationActionBottomSheet(
        reserva: reserva,
        newStatus: newStatus,
        actionLabel: actionLabel,
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
