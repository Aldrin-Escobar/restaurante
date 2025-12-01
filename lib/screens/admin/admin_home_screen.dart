import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/providers/auth_provider.dart';

/// Admin home screen with management options
class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Panel de Administración',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              context.push(AppRoutes.profile);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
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
                    '¡Hola, ${currentUser?.nombre ?? "Admin"}!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Gestiona tu restaurante desde aquí',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Management sections
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gestión de Menú',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildManagementCard(
                    context,
                    icon: Icons.restaurant_menu,
                    title: 'Gestión de Platos',
                    subtitle: 'Crear, editar y desactivar platos',
                    color: AppColors.primary,
                    onTap: () => context.push(AppRoutes.platosManagement),
                  ),
                  const SizedBox(height: 12),
                  _buildManagementCard(
                    context,
                    icon: Icons.local_offer,
                    title: 'Promociones',
                    subtitle: 'Configurar descuentos y ofertas',
                    color: AppColors.secondary,
                    onTap: () => context.push(AppRoutes.promotionsManagement),
                  ),
                  const SizedBox(height: 12),
                  _buildManagementCard(
                    context,
                    icon: Icons.calendar_today,
                    title: 'Menú del Día',
                    subtitle: 'Configurar platos especiales diarios',
                    color: AppColors.warning,
                    onTap: () => context.push(AppRoutes.dailyMenuManagement),
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    'Inventario',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildManagementCard(
                    context,
                    icon: Icons.inventory_2,
                    title: 'Gestión de Ingredientes',
                    subtitle: 'Crear, editar ingredientes y controlar stock',
                    color: Colors.teal,
                    onTap: () => context.push(AppRoutes.ingredientsManagement),
                  ),
                  const SizedBox(height: 12),
                  _buildManagementCard(
                    context,
                    icon: Icons.table_restaurant,
                    title: 'Gestión de Mesas',
                    subtitle: 'Configurar mesas del restaurante',
                    color: Colors.indigo,
                    onTap: () => context.push(AppRoutes.mesasManagement),
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    'Operaciones',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildManagementCard(
                    context,
                    icon: Icons.kitchen,
                    title: 'Panel de Cocina',
                    subtitle: 'Ver y gestionar pedidos activos',
                    color: AppColors.success,
                    onTap: () => context.push(AppRoutes.kitchenPanel),
                  ),
                  const SizedBox(height: 12),
                  _buildManagementCard(
                    context,
                    icon: Icons.assessment,
                    title: 'Reportes',
                    subtitle: 'Ver estadísticas y análisis',
                    color: AppColors.primaryDark,
                    onTap: () => context.push(AppRoutes.reportsDashboard),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      shadowColor: color.withValues(alpha: 0.2),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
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
}
