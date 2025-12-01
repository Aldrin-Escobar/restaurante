import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';
import '../../widgets/shared/custom_button.dart';

/// Bottom sheet for selecting date range for reports
class DateRangeBottomSheet extends StatefulWidget {
  final DateTime initialStartDate;
  final DateTime initialEndDate;
  final Function(DateTime start, DateTime end, String periodo)
  onDateRangeSelected;

  const DateRangeBottomSheet({
    super.key,
    required this.initialStartDate,
    required this.initialEndDate,
    required this.onDateRangeSelected,
  });

  @override
  State<DateRangeBottomSheet> createState() => _DateRangeBottomSheetState();
}

class _DateRangeBottomSheetState extends State<DateRangeBottomSheet> {
  late DateTime _startDate;
  late DateTime _endDate;
  String _selectedPeriodo = 'custom';

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;
  }

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.6,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seleccionar Período',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              'Períodos Predefinidos',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildPeriodChip('Hoy', 'dia', () {
                  final now = DateTime.now();
                  setState(() {
                    _startDate = DateTime(now.year, now.month, now.day);
                    _endDate = now;
                    _selectedPeriodo = 'dia';
                  });
                }),
                _buildPeriodChip('Esta Semana', 'semana', () {
                  final now = DateTime.now();
                  final startOfWeek = now.subtract(
                    Duration(days: now.weekday - 1),
                  );
                  setState(() {
                    _startDate = DateTime(
                      startOfWeek.year,
                      startOfWeek.month,
                      startOfWeek.day,
                    );
                    _endDate = now;
                    _selectedPeriodo = 'semana';
                  });
                }),
                _buildPeriodChip('Este Mes', 'mes', () {
                  final now = DateTime.now();
                  setState(() {
                    _startDate = DateTime(now.year, now.month, 1);
                    _endDate = now;
                    _selectedPeriodo = 'mes';
                  });
                }),
                _buildPeriodChip('Últimos 30 días', '30dias', () {
                  final now = DateTime.now();
                  setState(() {
                    _startDate = now.subtract(const Duration(days: 30));
                    _endDate = now;
                    _selectedPeriodo = '30dias';
                  });
                }),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Rango Personalizado',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDateSelector('Desde', _startDate, (date) {
                    setState(() {
                      _startDate = date;
                      _selectedPeriodo = 'custom';
                    });
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDateSelector('Hasta', _endDate, (date) {
                    setState(() {
                      _endDate = date;
                      _selectedPeriodo = 'custom';
                    });
                  }),
                ),
              ],
            ),
            const Spacer(),
            CustomButton(
              text: 'Aplicar',
              onPressed: () {
                widget.onDateRangeSelected(
                  _startDate,
                  _endDate,
                  _selectedPeriodo,
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodChip(String label, String periodo, VoidCallback onTap) {
    final isSelected = _selectedPeriodo == periodo;
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        label: Text(label),
        backgroundColor: isSelected ? AppColors.primary : Colors.grey.shade200,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildDateSelector(
    String label,
    DateTime date,
    Function(DateTime) onDateSelected,
  ) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          onDateSelected(picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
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
              _formatDate(date),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
