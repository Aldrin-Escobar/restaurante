import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/providers/home_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../models/promocion.dart';
import '../../models/plato_del_dia.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/empty_state_widget.dart';
import '../../widgets/shared/offline_banner.dart';
import '../catalog/plato_detail_bottom_sheet.dart';
import '../reservations/create_reservation_bottom_sheet.dart';

/// Home screen for cliente users
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _promoPageController = PageController();
  int _currentPromoPage = 0;

  @override
  void dispose() {
    _promoPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Restaurante Peruano',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Offline banner
          const OfflineBanner(),

          // Main content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(activePromotionsProvider);
                ref.invalidate(todayMenuProvider);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(24),
                          bottomRight: Radius.circular(24),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¡Hola, ${currentUser?.nombre ?? "Cliente"}!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Descubre nuestras promociones y platos del día',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Promotions banner carousel
                    _buildPromotionsBanner(),

                    // Shortcut buttons
                    _buildShortcutButtons(context, currentUser?.id),

                    // Today's menu section
                    _buildTodayMenu(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionsBanner() {
    final promotionsAsync = ref.watch(activePromotionsProvider);

    return promotionsAsync.when(
      data: (promotions) {
        if (promotions.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            const SizedBox(height: 20),
            SizedBox(
              height: 180,
              child: PageView.builder(
                controller: _promoPageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPromoPage = index;
                  });
                },
                itemCount: promotions.length,
                itemBuilder: (context, index) {
                  return _buildPromotionCard(promotions[index]);
                },
              ),
            ),
            const SizedBox(height: 12),
            // Page indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                promotions.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPromoPage == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPromoPage == index
                        ? AppColors.primary
                        : AppColors.textLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }

  Widget _buildPromotionCard(Promocion promocion) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.secondary, AppColors.secondaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.catalog);
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    promocion.tipoDescuento == 'PORCENTAJE'
                        ? '${promocion.valorDescuento.toInt()}% OFF'
                        : 'S/ ${promocion.valorDescuento.toStringAsFixed(2)} OFF',
                    style: const TextStyle(
                      color: AppColors.secondaryDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  promocion.titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (promocion.descripcion != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    promocion.descripcion!,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const Spacer(),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      color: Colors.white70,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      promocion.fechaFin != null
                          ? 'Válido hasta ${_formatDate(promocion.fechaFin!)}'
                          : 'Promoción permanente',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShortcutButtons(BuildContext context, int? userId) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Acciones rápidas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildShortcutButton(
                  icon: Icons.table_restaurant,
                  label: 'Reservar\nmesa',
                  color: AppColors.primary,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) =>
                          const CreateReservationBottomSheet(),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildShortcutButton(
                  icon: Icons.shopping_bag,
                  label: 'Pedir para\nllevar',
                  color: AppColors.success,
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.catalog);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildShortcutButton(
                  icon: Icons.replay,
                  label: 'Repetir\npedido',
                  color: AppColors.info,
                  onTap: () async {
                    if (userId == null) return;

                    // Get last order and navigate to cart
                    final lastOrder = await ref
                        .read(homeRepositoryProvider)
                        .getLastOrder(userId);

                    if (lastOrder != null && context.mounted) {
                      // TODO: Load order items into cart
                      Navigator.pushNamed(context, AppRoutes.cart);
                    } else if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No tienes pedidos anteriores'),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      shadowColor: color.withOpacity(0.2),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayMenu() {
    final menuAsync = ref.watch(todayMenuProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Menú del día',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.catalog);
                },
                child: const Text('Ver todo'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          menuAsync.when(
            data: (menuItems) {
              if (menuItems.isEmpty) {
                return EmptyStateWidget(
                  message: 'No hay platos del día disponibles',
                  icon: Icons.restaurant_menu,
                  actionText: 'Ver catálogo completo',
                  onAction: () {
                    Navigator.pushNamed(context, AppRoutes.catalog);
                  },
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: menuItems.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildMenuItemCard(menuItems[index]);
                },
              );
            },
            loading: () =>
                const LoadingIndicator(message: 'Cargando menú del día...'),
            error: (error, stack) => EmptyStateWidget(
              message: 'Error al cargar el menú del día',
              icon: Icons.error_outline,
              actionText: 'Reintentar',
              onAction: () {
                ref.invalidate(todayMenuProvider);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItemCard(PlatoDelDia menuItem) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Show plato detail bottom sheet
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) =>
                PlatoDetailBottomSheet(platoId: menuItem.plato.id),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Plato image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(8),
                  image: menuItem.plato.foto != null
                      ? DecorationImage(
                          image: NetworkImage(menuItem.plato.foto!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: menuItem.plato.foto == null
                    ? const Icon(
                        Icons.restaurant,
                        color: AppColors.textLight,
                        size: 32,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              // Plato info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            menuItem.plato.nombre,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (menuItem.esEspecial)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'ESPECIAL',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.warning,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (menuItem.plato.descripcion != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        menuItem.plato.descripcion!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'S/ ${menuItem.precio.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        if (menuItem.precio < menuItem.plato.precioBase) ...[
                          const SizedBox(width: 8),
                          Text(
                            'S/ ${menuItem.plato.precioBase.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textLight,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.textLight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}
