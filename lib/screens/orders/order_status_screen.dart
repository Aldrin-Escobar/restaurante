import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/order_provider.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';

class OrderStatusScreen extends ConsumerWidget {
  final int orderId;

  const OrderStatusScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estado del pedido'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: orderAsync.when(
        data: (pedido) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order status card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildStatusIndicator(pedido.estado),
                        const SizedBox(height: 24),
                        _buildStatusTimeline(pedido.estado),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Order details
                const Text(
                  'Detalles del pedido',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildDetailRow('Pedido #', pedido.id.toString()),
                        const Divider(height: 24),
                        _buildDetailRow('Tipo', pedido.tipo),
                        const Divider(height: 24),
                        _buildDetailRow(
                          'Total',
                          'S/ ${pedido.totalNeto.toStringAsFixed(2)}',
                        ),
                        const Divider(height: 24),
                        _buildDetailRow(
                          'Fecha',
                          _formatDateTime(pedido.creadoEn),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Order items
                if (pedido.detalles != null && pedido.detalles!.isNotEmpty) ...[
                  const Text(
                    'Items del pedido',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...pedido.detalles!.map((detalle) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          detalle.platoNombre ?? 'Plato #${detalle.platoId}',
                        ),
                        subtitle: Text(
                          'S/ ${detalle.precioUnitario.toStringAsFixed(2)} x ${detalle.cantidad}',
                        ),
                        trailing: Text(
                          'S/ ${detalle.subtotal.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          );
        },
        loading: () => const LoadingIndicator(),
        error: (error, stack) => ErrorDisplayWidget(message: error.toString()),
      ),
    );
  }

  Widget _buildStatusIndicator(String estado) {
    final statusInfo = _getStatusInfo(estado);
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: statusInfo['color'],
            shape: BoxShape.circle,
          ),
          child: Icon(statusInfo['icon'], color: Colors.white, size: 40),
        ),
        const SizedBox(height: 16),
        Text(
          statusInfo['title'],
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          statusInfo['subtitle'],
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildStatusTimeline(String currentEstado) {
    final estados = ['PENDIENTE', 'EN_PREPARACION', 'LISTO', 'ENTREGADO'];
    final currentIndex = estados.indexOf(currentEstado);

    return Column(
      children: List.generate(estados.length, (index) {
        final isCompleted = index <= currentIndex;
        final isLast = index == estados.length - 1;

        return Row(
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isCompleted ? AppColors.success : AppColors.divider,
                    shape: BoxShape.circle,
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : null,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: isCompleted ? AppColors.success : AppColors.divider,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _getEstadoLabel(estados[index]),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isCompleted ? FontWeight.w600 : FontWeight.normal,
                  color: isCompleted
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Map<String, dynamic> _getStatusInfo(String estado) {
    switch (estado) {
      case 'PENDIENTE':
        return {
          'icon': Icons.schedule,
          'color': AppColors.warning,
          'title': 'Pedido recibido',
          'subtitle': 'Tu pedido está en cola para ser preparado',
        };
      case 'EN_PREPARACION':
        return {
          'icon': Icons.restaurant,
          'color': AppColors.info,
          'title': 'En preparación',
          'subtitle': 'Estamos preparando tu pedido',
        };
      case 'LISTO':
        return {
          'icon': Icons.check_circle,
          'color': AppColors.success,
          'title': '¡Listo para recoger!',
          'subtitle': 'Tu pedido está listo, puedes pasar a recogerlo',
        };
      case 'ENTREGADO':
        return {
          'icon': Icons.done_all,
          'color': AppColors.success,
          'title': 'Entregado',
          'subtitle': 'Tu pedido ha sido entregado',
        };
      case 'CANCELADO':
        return {
          'icon': Icons.cancel,
          'color': AppColors.error,
          'title': 'Cancelado',
          'subtitle': 'Este pedido fue cancelado',
        };
      default:
        return {
          'icon': Icons.help,
          'color': AppColors.textSecondary,
          'title': 'Estado desconocido',
          'subtitle': '',
        };
    }
  }

  String _getEstadoLabel(String estado) {
    switch (estado) {
      case 'PENDIENTE':
        return 'Pedido recibido';
      case 'EN_PREPARACION':
        return 'En preparación';
      case 'LISTO':
        return 'Listo para recoger';
      case 'ENTREGADO':
        return 'Entregado';
      default:
        return estado;
    }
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
