import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/kitchen_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';
import '../../widgets/shared/empty_state_widget.dart';
import 'pedido_detail_bottom_sheet.dart';
import 'update_status_bottom_sheet.dart';

class KitchenPanelScreen extends ConsumerStatefulWidget {
  const KitchenPanelScreen({super.key});

  @override
  ConsumerState<KitchenPanelScreen> createState() => _KitchenPanelScreenState();
}

class _KitchenPanelScreenState extends ConsumerState<KitchenPanelScreen> {
  String? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Panel de Cocina'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: Text('Debes iniciar sesión')),
      );
    }

    // Use filtered provider if filter is selected, otherwise use realtime stream
    final pedidosAsync = _selectedFilter != null
        ? ref.watch(pedidosByStatusProvider(_selectedFilter!))
        : null;

    final pedidosStream = _selectedFilter == null
        ? ref.watch(activePedidosProvider)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Cocina'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Status filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppColors.surface,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Todos', null),
                  const SizedBox(width: 8),
                  _buildFilterChip('Pendiente', 'PENDIENTE'),
                  const SizedBox(width: 8),
                  _buildFilterChip('En Preparación', 'EN_PREPARACION'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Listo', 'LISTO'),
                ],
              ),
            ),
          ),
          // Orders list
          Expanded(
            child: _selectedFilter != null
                ? _buildFilteredList(pedidosAsync!)
                : _buildRealtimeList(pedidosStream!),
          ),
        ],
      ),
    );
  }

  Widget _buildFilteredList(AsyncValue pedidosAsync) {
    return pedidosAsync.when(
      data: (pedidos) {
        if (pedidos.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.restaurant_menu,
            message: 'No hay pedidos\ncon este estado',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(pedidosByStatusProvider(_selectedFilter!));
          },
          child: _buildOrdersList(pedidos),
        );
      },
      loading: () => const LoadingIndicator(),
      error: (error, stack) => ErrorDisplayWidget(message: error.toString()),
    );
  }

  Widget _buildRealtimeList(AsyncValue pedidosStream) {
    return pedidosStream.when(
      data: (pedidos) {
        if (pedidos.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.restaurant_menu,
            message: 'No hay pedidos activos\nLos pedidos aparecerán aquí',
          );
        }

        return _buildOrdersList(pedidos);
      },
      loading: () => const LoadingIndicator(),
      error: (error, stack) => ErrorDisplayWidget(message: error.toString()),
    );
  }

  Widget _buildOrdersList(List pedidos) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pedidos.length,
      itemBuilder: (context, index) {
        final pedido = pedidos[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: () {
              _showPedidoDetail(context, pedido.id);
            },
            borderRadius: BorderRadius.circular(12),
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
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '#${pedido.id}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pedido.tipo,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _formatTime(pedido.creadoEn),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      _buildStatusChip(pedido.estado),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getElapsedTime(pedido.creadoEn),
                        style: TextStyle(
                          fontSize: 14,
                          color: _getElapsedMinutes(pedido.creadoEn) > 30
                              ? AppColors.error
                              : AppColors.textSecondary,
                          fontWeight: _getElapsedMinutes(pedido.creadoEn) > 30
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          _showPedidoDetail(context, pedido.id);
                        },
                        icon: const Icon(Icons.visibility, size: 18),
                        label: const Text('Ver detalle'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () {
                          _showUpdateStatus(context, pedido);
                        },
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Actualizar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String label, String? value) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = selected ? value : null;
        });
      },
      selectedColor: AppColors.primary,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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

  void _showPedidoDetail(BuildContext context, int pedidoId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PedidoDetailBottomSheet(pedidoId: pedidoId),
    );
  }

  void _showUpdateStatus(BuildContext context, pedido) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => UpdateStatusBottomSheet(pedido: pedido),
    );
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _getElapsedTime(DateTime createdAt) {
    final elapsed = DateTime.now().difference(createdAt);
    final minutes = elapsed.inMinutes;

    if (minutes < 60) {
      return 'Hace $minutes min';
    } else {
      final hours = elapsed.inHours;
      return 'Hace $hours h';
    }
  }

  int _getElapsedMinutes(DateTime createdAt) {
    return DateTime.now().difference(createdAt).inMinutes;
  }
}
