import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/cart_provider.dart';
import '../../models/reserva.dart';
import '../../widgets/shared/custom_button.dart';
import '../../widgets/shared/empty_state_widget.dart';
import 'pickup_time_bottom_sheet.dart';
import 'order_confirmation_bottom_sheet.dart';
import 'order_type_selector_bottom_sheet.dart';
import 'dine_in_reservation_check_bottom_sheet.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final totals = ref.watch(cartTotalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: cartItems.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.shopping_cart_outlined,
              message:
                  'Tu carrito está vacío\nAgrega platos del menú para comenzar',
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              // Plato image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: item.plato.foto != null
                                    ? Image.network(
                                        item.plato.foto!,
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            _buildPlaceholder(),
                                      )
                                    : _buildPlaceholder(),
                              ),
                              const SizedBox(width: 12),
                              // Plato info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.plato.nombre,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (item.plato.promocionActiva != null)
                                      Row(
                                        children: [
                                          Text(
                                            'S/ ${item.plato.precioBase.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                              decoration:
                                                  TextDecoration.lineThrough,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'S/ ${item.plato.precioFinal.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.success,
                                            ),
                                          ),
                                        ],
                                      )
                                    else
                                      Text(
                                        'S/ ${item.plato.precioFinal.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    const SizedBox(height: 8),
                                    // Quantity controls
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            if (item.cantidad > 1) {
                                              cartNotifier.updateQuantity(
                                                item.plato.id,
                                                item.cantidad - 1,
                                              );
                                            } else {
                                              cartNotifier.removeItem(
                                                item.plato.id,
                                              );
                                            }
                                          },
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                          ),
                                          color: AppColors.primary,
                                          iconSize: 28,
                                        ),
                                        Text(
                                          '${item.cantidad}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            cartNotifier.updateQuantity(
                                              item.plato.id,
                                              item.cantidad + 1,
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.add_circle_outline,
                                          ),
                                          color: AppColors.primary,
                                          iconSize: 28,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Subtotal and remove
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      cartNotifier.removeItem(item.plato.id);
                                    },
                                    icon: const Icon(Icons.delete_outline),
                                    color: AppColors.error,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'S/ ${item.subtotal.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Totals section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildTotalRow(
                        'Subtotal',
                        totals['totalBruto']!,
                        isRegular: true,
                      ),
                      if (totals['descuentoTotal']! > 0) ...[
                        const SizedBox(height: 8),
                        _buildTotalRow(
                          'Descuento',
                          -totals['descuentoTotal']!,
                          isDiscount: true,
                        ),
                      ],
                      const SizedBox(height: 8),
                      _buildTotalRow(
                        'IGV (18%)',
                        totals['igv']!,
                        isRegular: true,
                      ),
                      const Divider(height: 24),
                      _buildTotalRow(
                        'Total',
                        totals['totalConIgv']!,
                        isBold: true,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: CustomButton(
                          text:
                              'Pagar S/ ${totals['totalConIgv']!.toStringAsFixed(2)}',
                          onPressed: () {
                            _showOrderTypeSelector(context, ref);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      color: AppColors.surfaceDark,
      child: const Icon(
        Icons.restaurant,
        color: AppColors.textSecondary,
        size: 32,
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    double amount, {
    bool isRegular = false,
    bool isDiscount = false,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isRegular ? 14 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isDiscount ? AppColors.success : AppColors.textPrimary,
          ),
        ),
        Text(
          'S/ ${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isRegular ? 14 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: isDiscount ? AppColors.success : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  void _showOrderTypeSelector(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => OrderTypeSelectorBottomSheet(
        onSelected: (orderType) {
          Navigator.pop(context);
          if (orderType == OrderType.takeaway) {
            // For takeaway, go directly to pickup time
            _showPickupTimeBottomSheet(context, ref, orderType, null);
          } else {
            // For DINE_IN, check if user has a reservation
            _showDineInReservationCheck(context, ref);
          }
        },
      ),
    );
  }

  void _showDineInReservationCheck(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DineInReservationCheckBottomSheet(
        onReservationFound: (reserva) {
          // User has a reservation, proceed with the order
          _showPickupTimeBottomSheet(context, ref, OrderType.dineIn, reserva);
        },
      ),
    );
  }

  void _showPickupTimeBottomSheet(
    BuildContext context,
    WidgetRef ref,
    OrderType orderType,
    Reserva? reserva,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PickupTimeBottomSheet(
        orderType: orderType,
        reserva: reserva,
        onConfirm: (pickupTime, notas) {
          Navigator.pop(context);
          _showOrderConfirmation(
            context,
            ref,
            pickupTime,
            notas,
            orderType,
            reserva,
          );
        },
      ),
    );
  }

  void _showOrderConfirmation(
    BuildContext context,
    WidgetRef ref,
    DateTime pickupTime,
    String? notas,
    OrderType orderType,
    Reserva? reserva,
  ) {
    final orderTypeString = orderType == OrderType.takeaway
        ? 'TAKEAWAY'
        : 'DINE_IN';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      builder: (context) => OrderConfirmationBottomSheet(
        pickupTime: pickupTime,
        notas: notas,
        orderType: orderTypeString,
        reservaId: reserva?.id,
        mesaId: reserva?.mesaId,
      ),
    );
  }
}
