import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/order_provider.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../widgets/shared/custom_button.dart';

class OrderConfirmationBottomSheet extends ConsumerStatefulWidget {
  final DateTime pickupTime;
  final String? notas;
  final String orderType; // 'TAKEAWAY' or 'DINE_IN'
  final int? reservaId; // For DINE_IN orders
  final int? mesaId; // For DINE_IN orders

  const OrderConfirmationBottomSheet({
    super.key,
    required this.pickupTime,
    this.notas,
    required this.orderType,
    this.reservaId,
    this.mesaId,
  });

  @override
  ConsumerState<OrderConfirmationBottomSheet> createState() =>
      _OrderConfirmationBottomSheetState();
}

class _OrderConfirmationBottomSheetState
    extends ConsumerState<OrderConfirmationBottomSheet> {
  bool _isProcessing = false;
  bool _isSuccess = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _createOrder();
  }

  Future<void> _createOrder() async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      final cartItems = ref.read(cartProvider);
      final totals = ref.read(cartTotalsProvider);

      // Prepare order items
      final items = cartItems.map((item) {
        return {
          'plato_id': item.plato.id,
          'cantidad': item.cantidad,
          'precio_unitario': item.plato.precioFinal,
          'subtotal': item.subtotal,
        };
      }).toList();

      // Create order
      await ref
          .read(orderRepositoryProvider)
          .createOrder(
            clienteId: user.id,
            tipo: widget.orderType,
            items: items,
            totalBruto: totals['totalBruto'] ?? 0,
            descuentoTotal: totals['descuentoTotal'] ?? 0,
            totalNeto:
                totals['subtotal'] ??
                0, // Subtotal sin IGV (el IGV se calcula en la vista)
            pickupTime: widget.pickupTime,
            notas: widget.notas,
            reservaId: widget.reservaId,
          );

      // Invalidate orders cache to refresh the list
      ref.invalidate(userOrdersProvider(user.id));

      // Clear cart
      ref.read(cartProvider.notifier).clear();

      setState(() {
        _isProcessing = false;
        _isSuccess = true;
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _isProcessing
            ? _buildProcessing()
            : _isSuccess
            ? _buildSuccess()
            : _buildError(),
      ),
    );
  }

  Widget _buildProcessing() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
        SizedBox(height: 24),
        Text(
          'Procesando tu pedido...',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8),
        Text(
          'Por favor espera un momento',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildSuccess() {
    final isTakeaway = widget.orderType == 'TAKEAWAY';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: const BoxDecoration(
            color: AppColors.success,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 48),
        ),
        const SizedBox(height: 24),
        const Text(
          '¡Pedido confirmado!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        // Show order type
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isTakeaway
                ? AppColors.warning.withOpacity(0.1)
                : AppColors.info.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isTakeaway ? Icons.takeout_dining : Icons.restaurant,
                size: 18,
                color: isTakeaway ? AppColors.warning : AppColors.info,
              ),
              const SizedBox(width: 8),
              Text(
                isTakeaway ? 'Para llevar' : 'Comer aquí',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isTakeaway ? AppColors.warning : AppColors.info,
                ),
              ),
            ],
          ),
        ),
        // Show table info for DINE_IN orders
        if (!isTakeaway && widget.mesaId != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.table_restaurant,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Mesa ${widget.mesaId}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          isTakeaway
              ? 'Recojo: ${_formatDateTime(widget.pickupTime)}'
              : 'Hora: ${_formatDateTime(widget.pickupTime)}',
          style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        Text(
          isTakeaway
              ? 'Te notificaremos cuando tu pedido esté listo'
              : 'Te avisaremos cuando tu pedido esté listo para servir',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            text: 'Ver mis pedidos',
            onPressed: () {
              // Close all bottom sheets and navigate to orders
              Navigator.of(context).popUntil((route) => route.isFirst);
              context.go(AppRoutes.orderHistory);
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            text: 'Volver al inicio',
            isOutlined: true,
            onPressed: () {
              // Close all bottom sheets and go to home
              Navigator.of(context).popUntil((route) => route.isFirst);
              context.go(AppRoutes.home);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: const BoxDecoration(
            color: AppColors.error,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close, color: Colors.white, size: 48),
        ),
        const SizedBox(height: 24),
        const Text(
          'Error al procesar pedido',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          _errorMessage ?? 'Ocurrió un error inesperado',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            text: 'Reintentar',
            onPressed: () {
              _createOrder();
            },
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
    );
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
