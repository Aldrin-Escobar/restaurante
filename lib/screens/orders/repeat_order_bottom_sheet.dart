import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/order_provider.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/providers/catalog_provider.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../widgets/shared/custom_button.dart';
import '../../widgets/shared/loading_indicator.dart';

class RepeatOrderBottomSheet extends ConsumerStatefulWidget {
  final int orderId;

  const RepeatOrderBottomSheet({super.key, required this.orderId});

  @override
  ConsumerState<RepeatOrderBottomSheet> createState() =>
      _RepeatOrderBottomSheetState();
}

class _RepeatOrderBottomSheetState
    extends ConsumerState<RepeatOrderBottomSheet> {
  bool _isLoading = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _isLoading
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LoadingIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando pedido...'),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.refresh, size: 64, color: AppColors.primary),
                  const SizedBox(height: 24),
                  const Text(
                    '¿Repetir este pedido?',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Los items se agregarán a tu carrito con los precios actuales',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: 'Sí, repetir pedido',
                      onPressed: _repeatOrder,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: 'Cancelar',
                      isOutlined: true,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _repeatOrder() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get order items with plato details
      final orderItems = await ref
          .read(orderRepositoryProvider)
          .getOrderItemsWithPlatos(widget.orderId);

      final cartNotifier = ref.read(cartProvider.notifier);

      // Add each item to cart with current prices
      for (final item in orderItems) {
        final platoData = item['platos'] as Map<String, dynamic>;

        // Fetch current plato with promotions
        final plato = await ref
            .read(catalogRepositoryProvider)
            .getPlatoDetail(platoData['id'] as int);

        // Add to cart with original quantity
        cartNotifier.addItem(plato, item['cantidad'] as int);
      }

      if (!mounted) return;

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pedido agregado al carrito'),
          backgroundColor: AppColors.success,
        ),
      );

      // Close bottom sheet and navigate to cart
      Navigator.of(context).pop();
      Navigator.of(context).pushNamed('/cart');
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error al cargar el pedido: ${e.toString()}';
      });
    }
  }
}
