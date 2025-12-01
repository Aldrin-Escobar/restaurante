import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/order_provider.dart';
import '../../core/providers/reservation_provider.dart';
import '../../models/reserva.dart';
import '../../models/pedido.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';
import '../../widgets/shared/empty_state_widget.dart';
import '../../core/utils/formatters.dart';
import '../orders/order_detail_bottom_sheet.dart';
import '../orders/repeat_order_bottom_sheet.dart';
import '../reservations/cancel_reservation_bottom_sheet.dart';

/// Combined history screen showing both reservations and orders
/// Requirements: 7.1, 7.2, 7.3, 7.4, 7.5
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Historial'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('Debes iniciar sesión para ver tu historial'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.event), text: 'Reservas'),
            Tab(icon: Icon(Icons.receipt_long), text: 'Pedidos'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ReservationsTab(userId: currentUser.id),
          _OrdersTab(userId: currentUser.id),
        ],
      ),
    );
  }
}

/// Tab showing reservations grouped into "Próximas" and "Pasadas"
/// Requirement 7.2
class _ReservationsTab extends ConsumerWidget {
  final int userId;

  const _ReservationsTab({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservationsAsync = ref.watch(userReservationsProvider(userId));

    return reservationsAsync.when(
      data: (reservations) {
        if (reservations.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.event_busy,
            message: 'No tienes reservas\nTus reservas aparecerán aquí',
          );
        }

        final now = DateTime.now();
        final futureReservations =
            reservations.where((r) => r.fechaHora.isAfter(now)).toList()
              ..sort((a, b) => a.fechaHora.compareTo(b.fechaHora));

        final pastReservations =
            reservations
                .where(
                  (r) =>
                      r.fechaHora.isBefore(now) ||
                      r.fechaHora.isAtSameMomentAs(now),
                )
                .toList()
              ..sort((a, b) => b.fechaHora.compareTo(a.fechaHora));

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(userReservationsProvider(userId));
            await ref.read(userReservationsProvider(userId).future);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Próximas reservations section
              if (futureReservations.isNotEmpty) ...[
                const Text(
                  'Próximas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...futureReservations.map(
                  (reserva) =>
                      _ReservationCard(reserva: reserva, isFuture: true),
                ),
                const SizedBox(height: 24),
              ],

              // Pasadas reservations section
              if (pastReservations.isNotEmpty) ...[
                const Text(
                  'Pasadas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...pastReservations.map(
                  (reserva) =>
                      _ReservationCard(reserva: reserva, isFuture: false),
                ),
              ],
            ],
          ),
        );
      },
      loading: () => const LoadingIndicator(),
      error: (error, stack) => ErrorDisplayWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(userReservationsProvider(userId)),
      ),
    );
  }
}

/// Card displaying reservation details
/// Requirements: 7.4
class _ReservationCard extends ConsumerWidget {
  final Reserva reserva;
  final bool isFuture;

  const _ReservationCard({required this.reserva, required this.isFuture});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showReservationDetails(context, reserva, isFuture, ref),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with status and confirmation code
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatusChip(reserva.estado),
                  if (reserva.codigoConfirmacion != null)
                    Text(
                      reserva.codigoConfirmacion!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 1,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Date and time
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    Formatters.formatDate(reserva.fechaHora),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.access_time,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    Formatters.formatTime(reserva.fechaHora),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Number of people
              Row(
                children: [
                  const Icon(
                    Icons.people,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${reserva.numPersonas} personas',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              // Notes if available
              if (reserva.notas != null && reserva.notas!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.note,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        reserva.notas!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              // Cancel button for future pending reservations
              if (isFuture && reserva.estado == 'PENDIENTE') ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _showCancelConfirmation(context, reserva, ref),
                    icon: const Icon(Icons.cancel, size: 18),
                    label: const Text('Cancelar reserva'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                  ),
                ),
              ],
            ],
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
        borderRadius: BorderRadius.circular(16),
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

  void _showReservationDetails(
    BuildContext context,
    Reserva reserva,
    bool isFuture,
    WidgetRef ref,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 20),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Title
            const Text(
              'Detalles de Reserva',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),

            // Details
            _buildDetailRow(
              Icons.confirmation_number,
              'Código',
              reserva.codigoConfirmacion ?? 'N/A',
            ),
            _buildDetailRow(
              Icons.calendar_today,
              'Fecha',
              Formatters.formatDate(reserva.fechaHora),
            ),
            _buildDetailRow(
              Icons.access_time,
              'Hora',
              Formatters.formatTime(reserva.fechaHora),
            ),
            _buildDetailRow(Icons.people, 'Personas', '${reserva.numPersonas}'),
            _buildDetailRow(
              Icons.info_outline,
              'Estado',
              _getStatusLabel(reserva.estado),
            ),
            if (reserva.notas != null && reserva.notas!.isNotEmpty)
              _buildDetailRow(Icons.note, 'Notas', reserva.notas!),

            const SizedBox(height: 24),

            // Actions
            if (isFuture && reserva.estado == 'PENDIENTE')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showCancelConfirmation(context, reserva, ref);
                  },
                  icon: const Icon(Icons.cancel),
                  label: const Text('Cancelar reserva'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Cerrar'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(String estado) {
    switch (estado) {
      case 'PENDIENTE':
        return 'Pendiente';
      case 'CONFIRMADA':
        return 'Confirmada';
      case 'CANCELADA':
        return 'Cancelada';
      case 'COMPLETADA':
        return 'Completada';
      default:
        return estado;
    }
  }

  void _showCancelConfirmation(
    BuildContext context,
    Reserva reserva,
    WidgetRef ref,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CancelReservationBottomSheet(
        reserva: reserva,
        onCancelled: () {
          ref.invalidate(userReservationsProvider(reserva.clienteId));
        },
      ),
    );
  }
}

/// Tab showing order history
/// Requirements: 7.3
class _OrdersTab extends ConsumerWidget {
  final int userId;

  const _OrdersTab({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(userOrdersProvider(userId));

    return ordersAsync.when(
      data: (orders) {
        if (orders.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.receipt_long_outlined,
            message: 'No tienes pedidos\nTus pedidos aparecerán aquí',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(userOrdersProvider(userId));
            await ref.read(userOrdersProvider(userId).future);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _OrderCard(order: order);
            },
          ),
        );
      },
      loading: () => const LoadingIndicator(),
      error: (error, stack) => ErrorDisplayWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(userOrdersProvider(userId)),
      ),
    );
  }
}

/// Card displaying order details
/// Requirements: 7.3, 7.5
class _OrderCard extends ConsumerWidget {
  final Pedido order;

  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showOrderDetail(context, order.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with order number and status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pedido #${order.id}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  _buildStatusChip(order.estado),
                ],
              ),
              const SizedBox(height: 12),

              // Order type and date
              Row(
                children: [
                  Icon(
                    order.tipo == 'TAKEAWAY'
                        ? Icons.shopping_bag_outlined
                        : Icons.restaurant,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    order.tipo,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.access_time,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(order.creadoEn),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Total and repeat button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total: S/ ${order.totalNeto.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  if (order.estado == 'ENTREGADO')
                    TextButton.icon(
                      onPressed: () =>
                          _showRepeatOrderConfirmation(context, ref, order.id),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Repetir'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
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

  void _showOrderDetail(BuildContext context, int orderId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => OrderDetailBottomSheet(orderId: orderId),
    );
  }

  void _showRepeatOrderConfirmation(
    BuildContext context,
    WidgetRef ref,
    int orderId,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RepeatOrderBottomSheet(orderId: orderId),
    );
  }

  String _formatDate(DateTime dateTime) {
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
    return '${dateTime.day} ${months[dateTime.month - 1]} - $hour:$minute';
  }
}
