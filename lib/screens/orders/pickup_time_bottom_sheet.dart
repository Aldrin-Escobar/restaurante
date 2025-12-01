import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/reserva.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../widgets/shared/custom_button.dart';
import '../../widgets/shared/custom_text_field.dart';
import 'order_type_selector_bottom_sheet.dart';

class PickupTimeBottomSheet extends StatefulWidget {
  final Function(DateTime pickupTime, String? notas) onConfirm;
  final OrderType orderType;
  final Reserva? reserva; // For DINE_IN orders

  const PickupTimeBottomSheet({
    super.key,
    required this.onConfirm,
    required this.orderType,
    this.reserva,
  });

  @override
  State<PickupTimeBottomSheet> createState() => _PickupTimeBottomSheetState();
}

class _PickupTimeBottomSheetState extends State<PickupTimeBottomSheet> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  final _notasController = TextEditingController();

  bool get _isTakeaway => widget.orderType == OrderType.takeaway;

  @override
  void initState() {
    super.initState();
    // If there's a reservation, use its date and time as default
    if (widget.reserva != null) {
      _selectedDate = widget.reserva!.fechaHora;
      _selectedTime = TimeOfDay.fromDateTime(widget.reserva!.fechaHora);
    }
  }

  @override
  void dispose() {
    _notasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: widget.reserva != null ? 0.85 : 0.75,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order type indicator
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _isTakeaway
                        ? AppColors.warning.withOpacity(0.1)
                        : AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isTakeaway ? Icons.takeout_dining : Icons.restaurant,
                        size: 18,
                        color: _isTakeaway ? AppColors.warning : AppColors.info,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isTakeaway ? 'Para llevar' : 'Comer aquí',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isTakeaway
                              ? AppColors.warning
                              : AppColors.info,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Show reservation info if DINE_IN
              if (widget.reserva != null) ...[
                const SizedBox(height: 16),
                _buildReservationInfo(),
              ],
              const SizedBox(height: 20),
              Text(
                _isTakeaway
                    ? 'Selecciona hora de recojo'
                    : 'Confirma hora de llegada',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isTakeaway
                    ? 'Tu pedido estará listo para recoger'
                    : 'Tu pedido estará listo cuando llegues',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              // Date selector
              _buildSelectorCard(
                icon: Icons.calendar_today,
                label: 'Fecha',
                value: _formatDate(_selectedDate),
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 12),
              // Time selector
              _buildSelectorCard(
                icon: Icons.access_time,
                label: 'Hora',
                value: _selectedTime.format(context),
                onTap: () => _selectTime(context),
              ),
              const SizedBox(height: 20),
              // Notes field
              CustomTextField(
                label: 'Notas adicionales (opcional)',
                hint: 'Ej: Sin cebolla, extra picante...',
                controller: _notasController,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              // Confirm button
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Confirmar pedido',
                  onPressed: () {
                    final pickupDateTime = DateTime(
                      _selectedDate.year,
                      _selectedDate.month,
                      _selectedDate.day,
                      _selectedTime.hour,
                      _selectedTime.minute,
                    );

                    // Validate that pickup time is in the future
                    if (pickupDateTime.isBefore(DateTime.now())) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _isTakeaway
                                ? 'La hora de recojo debe ser futura'
                                : 'La hora de llegada debe ser futura',
                          ),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      return;
                    }

                    widget.onConfirm(
                      pickupDateTime,
                      _notasController.text.trim().isEmpty
                          ? null
                          : _notasController.text.trim(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReservationInfo() {
    final reserva = widget.reserva!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.event_available, size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Tu reserva',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.table_restaurant,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                'Mesa ${reserva.mesaId ?? "Sin asignar"}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 16),
              const Icon(
                Icons.people,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                '${reserva.numPersonas} personas',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                Formatters.formatDate(reserva.fechaHora),
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 16),
              const Icon(
                Icons.access_time,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                Formatters.formatTime(reserva.fechaHora),
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelectorCard({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
