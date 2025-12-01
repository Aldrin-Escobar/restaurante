import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/order_provider.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../widgets/shared/loading_indicator.dart';

class OrderDetailBottomSheet extends ConsumerWidget {
  final int orderId;

  const OrderDetailBottomSheet({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return BaseBottomSheet(
      initialChildSize: 0.8,
      child: orderAsync.when(
        data: (pedido) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pedido #${pedido.id}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _buildStatusChip(pedido.estado),
                  ],
                ),
                const SizedBox(height: 20),
                // Order info
                _buildInfoRow(
                  Icons.access_time,
                  'Fecha',
                  _formatDateTime(pedido.creadoEn),
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  pedido.tipo == 'TAKEAWAY'
                      ? Icons.takeout_dining
                      : Icons.restaurant,
                  'Tipo',
                  pedido.tipo == 'TAKEAWAY' ? 'Para llevar' : 'Comer aquí',
                ),
                // Show mesa for DINE_IN orders
                if (pedido.tipo == 'DINE_IN' && pedido.mesaId != null) ...[
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    Icons.table_restaurant,
                    'Mesa',
                    'Mesa ${pedido.mesaId}',
                  ),
                ],
                const Divider(height: 32),
                // Order items
                const Text(
                  'Items del pedido',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                if (pedido.detalles != null && pedido.detalles!.isNotEmpty)
                  Expanded(
                    child: ListView.builder(
                      itemCount: pedido.detalles!.length,
                      itemBuilder: (context, index) {
                        final detalle = pedido.detalles![index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceDark,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    '${detalle.cantidad}x',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      detalle.platoNombre ??
                                          'Plato #${detalle.platoId}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'S/ ${detalle.precioUnitario.toStringAsFixed(2)} c/u',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                'S/ ${detalle.subtotal.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const Divider(height: 24),
                // Totals
                _buildTotalRow('Subtotal', pedido.totalBruto),
                if (pedido.descuentoTotal > 0) ...[
                  const SizedBox(height: 8),
                  _buildTotalRow(
                    'Descuento',
                    -pedido.descuentoTotal,
                    isDiscount: true,
                  ),
                ],
                const SizedBox(height: 8),
                _buildTotalRow('IGV (18%)', pedido.totalNeto * 0.18),
                const SizedBox(height: 8),
                _buildTotalRow('Total', pedido.totalNeto * 1.18, isBold: true),
              ],
            ),
          );
        },
        loading: () => const Padding(
          padding: EdgeInsets.all(20),
          child: LoadingIndicator(),
        ),
        error: (error, stack) => Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Text(
              'Error al cargar el pedido',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ),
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
      case 'EN_PREPARACION':
        color = AppColors.info;
        label = 'En preparación';
        break;
      case 'LISTO':
        color = AppColors.success;
        label = 'Listo';
        break;
      case 'ENTREGADO':
        color = AppColors.success;
        label = 'Entregado';
        break;
      case 'CANCELADO':
        color = AppColors.error;
        label = 'Cancelado';
        break;
      default:
        color = AppColors.textSecondary;
        label = estado;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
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
        Icon(icon, size: 20, color: AppColors.textSecondary),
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

  Widget _buildTotalRow(
    String label,
    double amount, {
    bool isDiscount = false,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isDiscount ? AppColors.success : AppColors.textPrimary,
          ),
        ),
        Text(
          'S/ ${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: isDiscount ? AppColors.success : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final months = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year} - $hour:$minute';
  }
}
