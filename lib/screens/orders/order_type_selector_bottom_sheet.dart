import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';

/// Enum for order types
enum OrderType { takeaway, dineIn }

/// Bottom sheet for selecting order type (Takeaway or Dine-In)
class OrderTypeSelectorBottomSheet extends StatefulWidget {
  final void Function(OrderType type) onSelected;

  const OrderTypeSelectorBottomSheet({super.key, required this.onSelected});

  @override
  State<OrderTypeSelectorBottomSheet> createState() =>
      _OrderTypeSelectorBottomSheetState();
}

class _OrderTypeSelectorBottomSheetState
    extends State<OrderTypeSelectorBottomSheet> {
  OrderType? _selectedType;

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.55,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            const Center(
              child: Text(
                '¿Cómo deseas tu pedido?',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Selecciona una opción para continuar',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 24),

            // Takeaway option
            _buildOptionCard(
              type: OrderType.takeaway,
              icon: Icons.takeout_dining,
              title: 'Para llevar',
              subtitle: 'Recoge tu pedido en el restaurante',
              isSelected: _selectedType == OrderType.takeaway,
            ),
            const SizedBox(height: 16),

            // Dine-In option
            _buildOptionCard(
              type: OrderType.dineIn,
              icon: Icons.restaurant,
              title: 'Comer aquí',
              subtitle: 'Disfruta tu pedido en el restaurante',
              isSelected: _selectedType == OrderType.dineIn,
            ),
            const Spacer(),

            // Continue button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedType != null
                    ? () => widget.onSelected(_selectedType!)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.primary.withOpacity(0.3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Continuar',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Cancel button
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required OrderType type,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedType = type;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.2)
                    : AppColors.divider,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 32,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primary,
                size: 28,
              ),
          ],
        ),
      ),
    );
  }
}
