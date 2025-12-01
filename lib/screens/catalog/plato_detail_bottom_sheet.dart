import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/catalog_provider.dart';
import '../../core/providers/cart_provider.dart';
import '../../models/plato.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';

/// Bottom sheet showing detailed information about a plato
class PlatoDetailBottomSheet extends ConsumerWidget {
  final int platoId;

  const PlatoDetailBottomSheet({super.key, required this.platoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final platoAsync = ref.watch(platoDetailProvider(platoId));

    return BaseBottomSheet(
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      child: platoAsync.when(
        data: (plato) => _buildContent(context, ref, plato),
        loading: () => const LoadingIndicator(message: 'Cargando detalles...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: 'Error al cargar el plato',
          onRetry: () => ref.refresh(platoDetailProvider(platoId)),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, Plato plato) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          if (plato.foto != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                plato.foto!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: AppColors.surfaceDark,
                  child: const Center(child: Icon(Icons.restaurant, size: 64)),
                ),
              ),
            )
          else
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.surfaceDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(child: Icon(Icons.restaurant, size: 64)),
            ),
          const SizedBox(height: 20),

          // Name
          Text(
            plato.nombre,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          // Price
          if (plato.promocionActiva != null) ...[
            Row(
              children: [
                Text(
                  'S/ ${plato.precioBase.toStringAsFixed(2)}',
                  style: const TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: AppColors.textLight,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'S/ ${plato.precioFinal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_offer,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    plato.promocionActiva!.titulo,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Text(
              'S/ ${plato.precioBase.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 28,
              ),
            ),
          ],
          const SizedBox(height: 20),

          // Description
          if (plato.descripcion != null) ...[
            const Text(
              'Descripción',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              plato.descripcion!,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Ingredients
          if (plato.ingredientes != null && plato.ingredientes!.isNotEmpty) ...[
            const Text(
              'Ingredientes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: plato.ingredientes!.map((ingrediente) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDark,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Text(
                    ingrediente.nombre,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],

          // Add to cart button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ref.read(cartProvider.notifier).addItem(plato, 1);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${plato.nombre} agregado al carrito'),
                    duration: const Duration(seconds: 2),
                    action: SnackBarAction(
                      label: 'Ver carrito',
                      textColor: Colors.white,
                      onPressed: () {
                        // El usuario puede ir al tab de carrito manualmente
                      },
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_shopping_cart),
                  SizedBox(width: 8),
                  Text(
                    'Agregar al carrito',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
