import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/reservation_provider.dart';
import '../../models/reserva.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart' as error_widget;
import '../../widgets/shared/empty_state_widget.dart';
import '../../core/utils/formatters.dart';
import 'reservation_detail_bottom_sheet.dart';

/// Screen showing user's reservations with future/past tabs
class ReservationsListScreen extends ConsumerStatefulWidget {
  const ReservationsListScreen({super.key});

  @override
  ConsumerState<ReservationsListScreen> createState() =>
      _ReservationsListScreenState();
}

class _ReservationsListScreenState extends ConsumerState<ReservationsListScreen>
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
        appBar: AppBar(title: const Text(AppStrings.myReservations)),
        body: const Center(
          child: Text('Debes iniciar sesión para ver tus reservas'),
        ),
      );
    }

    final reservationsAsync = ref.watch(
      userReservationsProvider(currentUser.id),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.myReservations),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: AppStrings.upcomingReservations),
            Tab(text: AppStrings.pastReservations),
          ],
        ),
      ),
      body: reservationsAsync.when(
        data: (reservations) {
          debugPrint('Total reservations loaded: ${reservations.length}');
          for (var r in reservations) {
            debugPrint('Reserva ${r.id}: ${r.fechaHora} - estado: ${r.estado}');
          }

          final now = DateTime.now();
          final futureReservations = reservations
              .where((r) => r.fechaHora.isAfter(now))
              .toList();
          final pastReservations = reservations
              .where(
                (r) =>
                    r.fechaHora.isBefore(now) ||
                    r.fechaHora.isAtSameMomentAs(now),
              )
              .toList();

          debugPrint('Future reservations: ${futureReservations.length}');
          debugPrint('Past reservations: ${pastReservations.length}');

          return TabBarView(
            controller: _tabController,
            children: [
              _buildReservationsList(futureReservations, isFuture: true),
              _buildReservationsList(pastReservations, isFuture: false),
            ],
          );
        },
        loading: () => const LoadingIndicator(),
        error: (error, stack) => error_widget.ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(userReservationsProvider(currentUser.id)),
        ),
      ),
    );
  }

  Widget _buildReservationsList(
    List<Reserva> reservations, {
    required bool isFuture,
  }) {
    if (reservations.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.event_busy,
        message: isFuture
            ? 'No tienes reservas próximas'
            : 'No tienes reservas pasadas',
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final currentUser = ref.read(currentUserProvider);
        if (currentUser != null) {
          ref.invalidate(userReservationsProvider(currentUser.id));
          await ref.read(userReservationsProvider(currentUser.id).future);
        }
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reservations.length,
        itemBuilder: (context, index) {
          final reserva = reservations[index];
          return _buildReservationCard(reserva, isFuture: isFuture);
        },
      ),
    );
  }

  Widget _buildReservationCard(Reserva reserva, {required bool isFuture}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showReservationDetails(reserva, isFuture: isFuture),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatusChip(reserva.estado),
                  Text(
                    reserva.codigoConfirmacion ?? '',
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
                    '${reserva.numPersonas ?? 0} personas',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (reserva.mesaId != null) ...[
                    const SizedBox(width: 16),
                    const Icon(
                      Icons.table_restaurant,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Mesa ${reserva.mesaId}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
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

              // Cancel button for future reservations
              if (isFuture && reserva.estado == 'PENDIENTE') ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showCancelConfirmation(reserva),
                    icon: const Icon(Icons.cancel, size: 18),
                    label: const Text(AppStrings.cancelReservation),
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
        color: color.withOpacity(0.1),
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

  void _showReservationDetails(Reserva reserva, {required bool isFuture}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          ReservationDetailBottomSheet(reserva: reserva, isFuture: isFuture),
    );
  }

  void _showCancelConfirmation(Reserva reserva) {
    // Now handled by ReservationDetailBottomSheet
    _showReservationDetails(reserva, isFuture: true);
  }
}
