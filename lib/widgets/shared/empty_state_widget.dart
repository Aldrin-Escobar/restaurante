import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';

/// Empty state widget
class EmptyStateWidget extends StatelessWidget {
  final String message;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onAction;
  final String? actionText;
  final Widget? illustration;

  const EmptyStateWidget({
    super.key,
    required this.message,
    this.subtitle,
    this.icon,
    this.onAction,
    this.actionText,
    this.illustration,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (illustration != null)
              illustration!
            else
              Icon(
                icon ?? Icons.inbox_outlined,
                size: AppSpacing.iconXxl,
                color: AppColors.textLight,
              ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
            if (onAction != null && actionText != null) ...[
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(actionText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty cart state
class EmptyCartState extends StatelessWidget {
  final VoidCallback? onBrowseCatalog;

  const EmptyCartState({super.key, this.onBrowseCatalog});

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.shopping_cart_outlined,
      message: 'Tu carrito está vacío',
      subtitle: 'Agrega algunos platos deliciosos para comenzar',
      actionText: 'Ver Catálogo',
      onAction: onBrowseCatalog,
    );
  }
}

/// Empty orders state
class EmptyOrdersState extends StatelessWidget {
  final VoidCallback? onCreateOrder;

  const EmptyOrdersState({super.key, this.onCreateOrder});

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.receipt_long_outlined,
      message: 'No tienes pedidos',
      subtitle: 'Realiza tu primer pedido y aparecerá aquí',
      actionText: 'Hacer Pedido',
      onAction: onCreateOrder,
    );
  }
}

/// Empty reservations state
class EmptyReservationsState extends StatelessWidget {
  final VoidCallback? onCreateReservation;

  const EmptyReservationsState({super.key, this.onCreateReservation});

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.event_seat_outlined,
      message: 'No tienes reservas',
      subtitle: 'Reserva una mesa para disfrutar en el restaurante',
      actionText: 'Reservar Mesa',
      onAction: onCreateReservation,
    );
  }
}

/// Empty search results state
class EmptySearchState extends StatelessWidget {
  final String? searchQuery;

  const EmptySearchState({super.key, this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.search_off,
      message: 'No se encontraron resultados',
      subtitle: searchQuery != null
          ? 'No hay resultados para "$searchQuery"'
          : 'Intenta con otros términos de búsqueda',
    );
  }
}

/// No internet connection state
class NoConnectionState extends StatelessWidget {
  final VoidCallback? onRetry;

  const NoConnectionState({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.wifi_off,
      message: 'Sin conexión',
      subtitle: 'Verifica tu conexión a internet e intenta de nuevo',
      actionText: 'Reintentar',
      onAction: onRetry,
    );
  }
}
