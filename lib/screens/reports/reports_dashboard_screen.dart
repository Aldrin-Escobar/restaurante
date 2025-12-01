import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/reports_provider.dart';
import '../../widgets/shared/loading_indicator.dart';
import '../../widgets/shared/error_widget.dart';
import 'date_range_bottom_sheet.dart';
import 'export_options_bottom_sheet.dart';

/// Reports dashboard screen for Gerente role
/// Validates: Requirements 15.1, 15.2, 15.3, 15.4, 15.5, 16.1, 16.2, 16.3, 16.4, 16.5
class ReportsDashboardScreen extends ConsumerStatefulWidget {
  const ReportsDashboardScreen({super.key});

  @override
  ConsumerState<ReportsDashboardScreen> createState() =>
      _ReportsDashboardScreenState();
}

class _ReportsDashboardScreenState
    extends ConsumerState<ReportsDashboardScreen> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  String _periodo = 'mes';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard de Reportes'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _showDateRangePicker,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _showExportOptions,
          ),
        ],
      ),
      body: DefaultTabController(
        length: 5,
        child: Column(
          children: [
            _buildDateRangeHeader(),
            const TabBar(
              isScrollable: true,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(text: 'Ventas'),
                Tab(text: 'Por Plato'),
                Tab(text: 'Promociones'),
                Tab(text: 'Márgenes'),
                Tab(text: 'Top/Menos'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildSalesTab(),
                  _buildSalesByPlatoTab(),
                  _buildPromotionsTab(),
                  _buildMarginsTab(),
                  _buildTopLeastTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.primary.withValues(alpha: 0.1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Período seleccionado',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                '${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Chip(
            label: Text(_periodo.toUpperCase()),
            backgroundColor: AppColors.primary,
            labelStyle: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesTab() {
    final dateRange = DateRange(
      inicio: _startDate,
      fin: _endDate,
      periodo: _periodo,
    );
    final reportAsync = ref.watch(salesReportProvider(dateRange));

    return reportAsync.when(
      data: (report) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(
              'Total Ventas',
              'S/ ${report.totalVentas.toStringAsFixed(2)}',
              Icons.attach_money,
              Colors.green,
            ),
            const SizedBox(height: 12),
            _buildSummaryCard(
              'Número de Pedidos',
              report.numPedidos.toString(),
              Icons.receipt_long,
              Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildSummaryCard(
              'Promedio por Pedido',
              'S/ ${(report.totalVentas / (report.numPedidos > 0 ? report.numPedidos : 1)).toStringAsFixed(2)}',
              Icons.trending_up,
              Colors.orange,
            ),
            const SizedBox(height: 24),
            const Text(
              'Gráfico de Ventas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(height: 200, child: _buildSalesChart(report)),
          ],
        ),
      ),
      loading: () => const Center(child: LoadingIndicator()),
      error: (error, stack) => Center(
        child: ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(salesReportProvider(dateRange));
          },
        ),
      ),
    );
  }

  Widget _buildSalesByPlatoTab() {
    final dateRange = DateRange(inicio: _startDate, fin: _endDate);
    final salesAsync = ref.watch(salesByPlatoProvider(dateRange));

    return salesAsync.when(
      data: (ventas) {
        if (ventas.isEmpty) {
          return const Center(
            child: Text('No hay datos de ventas para este período'),
          );
        }

        // Sort by cantidad vendida descending
        ventas.sort((a, b) => b.cantidadVendida.compareTo(a.cantidadVendida));

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 250,
                child: _buildPlatoSalesChart(ventas.take(10).toList()),
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: ventas.length,
                itemBuilder: (context, index) {
                  final venta = ventas[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(venta.plato.nombre),
                      subtitle: Text('Cantidad: ${venta.cantidadVendida}'),
                      trailing: Text(
                        'S/ ${venta.totalVentas.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: LoadingIndicator()),
      error: (error, stack) => Center(
        child: ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(salesByPlatoProvider(dateRange));
          },
        ),
      ),
    );
  }

  Widget _buildPromotionsTab() {
    final dateRange = DateRange(inicio: _startDate, fin: _endDate);
    final promotionsAsync = ref.watch(salesByPromotionProvider(dateRange));

    return promotionsAsync.when(
      data: (promociones) {
        if (promociones.isEmpty) {
          return const Center(
            child: Text('No hay datos de promociones para este período'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: promociones.length,
          itemBuilder: (context, index) {
            final promo = promociones[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      promo.promocion.titulo,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pedidos',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              promo.numPedidos.toString(),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Descuento Total',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              'S/ ${promo.descuentoTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: LoadingIndicator()),
      error: (error, stack) => Center(
        child: ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(salesByPromotionProvider(dateRange));
          },
        ),
      ),
    );
  }

  Widget _buildMarginsTab() {
    final dateRange = DateRange(inicio: _startDate, fin: _endDate);
    final marginsAsync = ref.watch(marginByPlatoProvider(dateRange));

    return marginsAsync.when(
      data: (margenes) {
        if (margenes.isEmpty) {
          return const Center(
            child: Text('No hay datos de márgenes para este período'),
          );
        }

        // Sort by margen total descending
        margenes.sort((a, b) => b.margenTotal.compareTo(a.margenTotal));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: margenes.length,
          itemBuilder: (context, index) {
            final margen = margenes[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      margen.plato.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildMarginInfo(
                          'Cantidad',
                          margen.cantidadVendida.toString(),
                        ),
                        _buildMarginInfo(
                          'Margen Unit.',
                          'S/ ${margen.margenUnitario.toStringAsFixed(2)}',
                        ),
                        _buildMarginInfo(
                          'Margen Total',
                          'S/ ${margen.margenTotal.toStringAsFixed(2)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: LoadingIndicator()),
      error: (error, stack) => Center(
        child: ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(marginByPlatoProvider(dateRange));
          },
        ),
      ),
    );
  }

  Widget _buildTopLeastTab() {
    final dateRange = DateRange(inicio: _startDate, fin: _endDate);
    final topAsync = ref.watch(topSellingPlatosProvider(dateRange));
    final leastAsync = ref.watch(leastSellingPlatosProvider(dateRange));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top 10 Más Vendidos',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          topAsync.when(
            data: (top) => _buildTopLeastList(top, true),
            loading: () => const LoadingIndicator(),
            error: (error, stack) => ErrorDisplayWidget(
              message: error.toString(),
              onRetry: () {
                ref.invalidate(topSellingPlatosProvider(dateRange));
              },
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Top 10 Menos Vendidos',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          leastAsync.when(
            data: (least) => _buildTopLeastList(least, false),
            loading: () => const LoadingIndicator(),
            error: (error, stack) => ErrorDisplayWidget(
              message: error.toString(),
              onRetry: () {
                ref.invalidate(leastSellingPlatosProvider(dateRange));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopLeastList(List<dynamic> items, bool isTop) {
    if (items.isEmpty) {
      return const Center(child: Text('No hay datos disponibles'));
    }

    return Column(
      children: items.asMap().entries.map((entry) {
        final index = entry.key;
        final venta = entry.value;
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: isTop && index < 3
              ? Colors.amber.withValues(alpha: 0.1)
              : null,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isTop && index < 3
                  ? Colors.amber
                  : AppColors.primary.withValues(alpha: 0.7),
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(venta.plato.nombre),
            subtitle: Text('Cantidad: ${venta.cantidadVendida}'),
            trailing: Text(
              'S/ ${venta.totalVentas.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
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
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarginInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSalesChart(dynamic report) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: report.totalVentas * 1.2,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text(
                  _periodo.toUpperCase(),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  'S/${value.toInt()}',
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(
                toY: report.totalVentas,
                color: AppColors.primary,
                width: 40,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlatoSalesChart(List<dynamic> ventas) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: ventas.first.cantidadVendida.toDouble() * 1.2,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${ventas[groupIndex].plato.nombre}\n${ventas[groupIndex].cantidadVendida}',
                const TextStyle(color: Colors.white),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < ventas.length) {
                  final nombre = ventas[value.toInt()].plato.nombre;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      nombre.length > 8
                          ? '${nombre.substring(0, 8)}...'
                          : nombre,
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: ventas.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.cantidadVendida.toDouble(),
                color: AppColors.primary,
                width: 16,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _showDateRangePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DateRangeBottomSheet(
        initialStartDate: _startDate,
        initialEndDate: _endDate,
        onDateRangeSelected: (start, end, periodo) {
          setState(() {
            _startDate = start;
            _endDate = end;
            _periodo = periodo;
          });
        },
      ),
    );
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          ExportOptionsBottomSheet(startDate: _startDate, endDate: _endDate),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
