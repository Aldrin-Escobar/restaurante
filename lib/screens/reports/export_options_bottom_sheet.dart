import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/reports_provider.dart';
import '../../widgets/shared/bottom_sheets/base_bottom_sheet.dart';

/// Bottom sheet for exporting reports
class ExportOptionsBottomSheet extends ConsumerStatefulWidget {
  final DateTime startDate;
  final DateTime endDate;

  const ExportOptionsBottomSheet({
    super.key,
    required this.startDate,
    required this.endDate,
  });

  @override
  ConsumerState<ExportOptionsBottomSheet> createState() =>
      _ExportOptionsBottomSheetState();
}

class _ExportOptionsBottomSheetState
    extends ConsumerState<ExportOptionsBottomSheet> {
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Exportar Reporte',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Período: ${_formatDate(widget.startDate)} - ${_formatDate(widget.endDate)}',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            if (_isExporting)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Generando reporte...'),
                  ],
                ),
              )
            else
              Expanded(
                child: ListView(
                  children: [
                    _buildExportOption(
                      'Ventas Totales (CSV)',
                      Icons.attach_money,
                      () => _exportReport('ventas'),
                    ),
                    _buildExportOption(
                      'Ventas por Plato (CSV)',
                      Icons.restaurant,
                      () => _exportReport('ventas_por_plato'),
                    ),
                    _buildExportOption(
                      'Márgenes (CSV)',
                      Icons.trending_up,
                      () => _exportReport('margenes'),
                    ),
                    _buildExportOption(
                      'Top Vendidos (CSV)',
                      Icons.star,
                      () => _exportReport('top_vendidos'),
                    ),
                    _buildExportOption(
                      'Menos Vendidos (CSV)',
                      Icons.trending_down,
                      () => _exportReport('menos_vendidos'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportOption(String title, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title),
        trailing: const Icon(Icons.download),
        onTap: onTap,
      ),
    );
  }

  Future<void> _exportReport(String reportType) async {
    setState(() {
      _isExporting = true;
    });

    try {
      final repository = ref.read(reportsRepositoryProvider);
      final csvContent = await repository.exportReportToCSV(
        reportType,
        widget.startDate,
        widget.endDate,
      );

      // Save to temporary file
      final directory = await getTemporaryDirectory();
      final fileName =
          '${reportType}_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(csvContent);

      // Share the file
      await Share.shareXFiles([
        XFile(file.path),
      ], subject: 'Reporte: $reportType');

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reporte exportado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
