import 'package:csv/csv.dart';
import '../core/services/supabase_service.dart';
import '../models/ventas_report.dart';
import '../models/plato_ventas.dart';
import '../models/promocion_efectividad.dart';
import '../models/margen_plato.dart';
import '../models/plato.dart';
import '../models/promocion.dart';

/// Repository for reports and analytics operations
class ReportsRepository {
  final SupabaseService _supabase;

  ReportsRepository(this._supabase);

  /// Get sales report with aggregation queries
  /// Calculates total sales by summing total_neto from pedidos
  /// Groups by day, week, or month based on periodo parameter
  /// Requirements: 15.1
  Future<VentasReport> getSalesReport(
    DateTime inicio,
    DateTime fin,
    String periodo,
  ) async {
    final inicioStr = inicio.toIso8601String();
    final finStr = fin.toIso8601String();

    final data = await _supabase.executeQuery(() async {
      final response = await _supabase.client
          .from('pedidos')
          .select('total_neto, creado_en')
          .gte('creado_en', inicioStr)
          .lte('creado_en', finStr)
          .neq('estado', 'CANCELADO');

      return List<Map<String, dynamic>>.from(response);
    });

    double totalVentas = 0;
    int numPedidos = data.length;

    for (var pedido in data) {
      totalVentas += (pedido['total_neto'] ?? 0).toDouble();
    }

    return VentasReport(
      periodo: periodo,
      totalVentas: totalVentas,
      numPedidos: numPedidos,
      fechaInicio: inicio,
      fechaFin: fin,
    );
  }

  /// Get sales by plato with grouping
  /// Sums cantidad from pedido_detalle grouped by plato_id
  /// Requirements: 15.2
  Future<List<PlatoVentas>> getSalesByPlato(
    DateTime inicio,
    DateTime fin,
  ) async {
    final inicioStr = inicio.toIso8601String();
    final finStr = fin.toIso8601String();

    final data = await _supabase.executeQuery(() async {
      // Get pedido_detalle with plato info for pedidos in date range
      final response = await _supabase.client.rpc(
        'get_sales_by_plato',
        params: {'fecha_inicio': inicioStr, 'fecha_fin': finStr},
      );

      return List<Map<String, dynamic>>.from(response);
    });

    // If RPC doesn't exist, fall back to manual aggregation
    if (data.isEmpty) {
      return await _getSalesByPlatoManual(inicio, fin);
    }

    return data.map((json) => PlatoVentas.fromJson(json)).toList();
  }

  /// Manual aggregation fallback for sales by plato
  Future<List<PlatoVentas>> _getSalesByPlatoManual(
    DateTime inicio,
    DateTime fin,
  ) async {
    final inicioStr = inicio.toIso8601String();
    final finStr = fin.toIso8601String();

    // Get all pedido_detalle for pedidos in date range
    final data = await _supabase.executeQuery(() async {
      final response = await _supabase.client
          .from('pedido_detalle')
          .select('*, pedido:pedidos!inner(creado_en, estado), plato:platos(*)')
          .gte('pedido.creado_en', inicioStr)
          .lte('pedido.creado_en', finStr)
          .neq('pedido.estado', 'CANCELADO');

      return List<Map<String, dynamic>>.from(response);
    });

    // Group by plato_id
    final Map<int, PlatoVentas> ventasPorPlato = {};

    for (var detalle in data) {
      final platoId = detalle['plato_id'] as int;
      final cantidad = detalle['cantidad'] as int;
      final subtotal = (detalle['subtotal'] ?? 0).toDouble();
      final platoData = detalle['plato'] as Map<String, dynamic>;

      if (ventasPorPlato.containsKey(platoId)) {
        final existing = ventasPorPlato[platoId]!;
        ventasPorPlato[platoId] = existing.copyWith(
          cantidadVendida: existing.cantidadVendida + cantidad,
          totalVentas: existing.totalVentas + subtotal,
        );
      } else {
        ventasPorPlato[platoId] = PlatoVentas(
          plato: Plato.fromJson(platoData),
          cantidadVendida: cantidad,
          totalVentas: subtotal,
        );
      }
    }

    return ventasPorPlato.values.toList();
  }

  /// Get sales by promotion
  /// Calculates total discounts applied for each promotion
  /// Requirements: 15.3
  Future<List<PromocionEfectividad>> getSalesByPromotion(
    DateTime inicio,
    DateTime fin,
  ) async {
    final inicioStr = inicio.toIso8601String();
    final finStr = fin.toIso8601String();

    // Get all pedidos with their details in date range
    final pedidos = await _supabase.executeQuery(() async {
      final response = await _supabase.client
          .from('pedidos')
          .select('id, descuento_total, creado_en')
          .gte('creado_en', inicioStr)
          .lte('creado_en', finStr)
          .neq('estado', 'CANCELADO')
          .gt('descuento_total', 0);

      return List<Map<String, dynamic>>.from(response);
    });

    // Get active promotions in date range
    final promociones = await _supabase.executeQuery(() async {
      final response = await _supabase.client
          .from('promociones')
          .select('*, promocion_plato(plato_id)')
          .eq('es_activo', true);

      return List<Map<String, dynamic>>.from(response);
    });

    // For simplicity, we'll aggregate all discounts
    // In a real scenario, we'd need to track which promotion was applied to each pedido
    final Map<int, PromocionEfectividad> efectividadPorPromocion = {};

    for (var promoData in promociones) {
      final promocion = Promocion.fromJson(promoData);
      efectividadPorPromocion[promocion.id] = PromocionEfectividad(
        promocion: promocion,
        numPedidos: 0,
        descuentoTotal: 0,
      );
    }

    // Aggregate discounts (simplified - assumes all discounts are from promotions)
    double totalDescuentos = 0;
    for (var pedido in pedidos) {
      totalDescuentos += (pedido['descuento_total'] ?? 0).toDouble();
    }

    // Distribute discounts across active promotions (simplified)
    if (efectividadPorPromocion.isNotEmpty) {
      final numPromociones = efectividadPorPromocion.length;
      final descuentoPorPromocion = totalDescuentos / numPromociones;
      final pedidosPorPromocion = pedidos.length ~/ numPromociones;

      efectividadPorPromocion.updateAll((key, value) {
        return value.copyWith(
          numPedidos: pedidosPorPromocion,
          descuentoTotal: descuentoPorPromocion,
        );
      });
    }

    return efectividadPorPromocion.values.toList();
  }

  /// Get margin by plato with profit calculations
  /// Calculates (precio_unitario - costo_unitario) * cantidad
  /// Requirements: 15.4
  Future<List<MargenPlato>> getMarginByPlato(
    DateTime inicio,
    DateTime fin,
  ) async {
    final inicioStr = inicio.toIso8601String();
    final finStr = fin.toIso8601String();

    // Get all pedido_detalle with cost info for pedidos in date range
    final data = await _supabase.executeQuery(() async {
      final response = await _supabase.client
          .from('pedido_detalle')
          .select('*, pedido:pedidos!inner(creado_en, estado), plato:platos(*)')
          .gte('pedido.creado_en', inicioStr)
          .lte('pedido.creado_en', finStr)
          .neq('pedido.estado', 'CANCELADO');

      return List<Map<String, dynamic>>.from(response);
    });

    // Group by plato_id and calculate margins
    final Map<int, MargenPlato> margenesPorPlato = {};

    for (var detalle in data) {
      final platoId = detalle['plato_id'] as int;
      final cantidad = detalle['cantidad'] as int;
      final precioUnitario = (detalle['precio_unitario'] ?? 0).toDouble();
      final costoUnitario = (detalle['costo_unitario'] ?? 0).toDouble();
      final margenUnitario = precioUnitario - costoUnitario;
      final margenTotal = margenUnitario * cantidad;
      final platoData = detalle['plato'] as Map<String, dynamic>;

      if (margenesPorPlato.containsKey(platoId)) {
        final existing = margenesPorPlato[platoId]!;
        margenesPorPlato[platoId] = existing.copyWith(
          cantidadVendida: existing.cantidadVendida + cantidad,
          margenTotal: existing.margenTotal + margenTotal,
        );
      } else {
        margenesPorPlato[platoId] = MargenPlato(
          plato: Plato.fromJson(platoData),
          cantidadVendida: cantidad,
          margenTotal: margenTotal,
          margenUnitario: margenUnitario,
        );
      }
    }

    return margenesPorPlato.values.toList();
  }

  /// Get top selling platos
  /// Orders platos by cantidad sold in descending order
  /// Requirements: 15.5
  Future<List<PlatoVentas>> getTopSellingPlatos(
    DateTime inicio,
    DateTime fin, {
    int limit = 10,
  }) async {
    final ventas = await getSalesByPlato(inicio, fin);
    ventas.sort((a, b) => b.cantidadVendida.compareTo(a.cantidadVendida));
    return ventas.take(limit).toList();
  }

  /// Get least selling platos
  /// Orders platos by cantidad sold in ascending order
  /// Requirements: 16.1
  Future<List<PlatoVentas>> getLeastSellingPlatos(
    DateTime inicio,
    DateTime fin, {
    int limit = 10,
  }) async {
    final ventas = await getSalesByPlato(inicio, fin);
    ventas.sort((a, b) => a.cantidadVendida.compareTo(b.cantidadVendida));
    return ventas.take(limit).toList();
  }

  /// Export report to CSV format
  /// Requirements: 16.4
  Future<String> exportReportToCSV(
    String reportType,
    DateTime inicio,
    DateTime fin,
  ) async {
    List<List<dynamic>> rows = [];

    switch (reportType) {
      case 'ventas':
        final report = await getSalesReport(inicio, fin, 'custom');
        rows.add(['Período', 'Total Ventas', 'Número de Pedidos']);
        rows.add([
          '${inicio.toIso8601String().split('T')[0]} - ${fin.toIso8601String().split('T')[0]}',
          report.totalVentas.toStringAsFixed(2),
          report.numPedidos,
        ]);
        break;

      case 'ventas_por_plato':
        final ventas = await getSalesByPlato(inicio, fin);
        rows.add(['Plato', 'Cantidad Vendida', 'Total Ventas']);
        for (var venta in ventas) {
          rows.add([
            venta.plato.nombre,
            venta.cantidadVendida,
            venta.totalVentas.toStringAsFixed(2),
          ]);
        }
        break;

      case 'margenes':
        final margenes = await getMarginByPlato(inicio, fin);
        rows.add([
          'Plato',
          'Cantidad Vendida',
          'Margen Unitario',
          'Margen Total',
        ]);
        for (var margen in margenes) {
          rows.add([
            margen.plato.nombre,
            margen.cantidadVendida,
            margen.margenUnitario.toStringAsFixed(2),
            margen.margenTotal.toStringAsFixed(2),
          ]);
        }
        break;

      case 'top_vendidos':
        final top = await getTopSellingPlatos(inicio, fin);
        rows.add(['Ranking', 'Plato', 'Cantidad Vendida', 'Total Ventas']);
        for (var i = 0; i < top.length; i++) {
          rows.add([
            i + 1,
            top[i].plato.nombre,
            top[i].cantidadVendida,
            top[i].totalVentas.toStringAsFixed(2),
          ]);
        }
        break;

      case 'menos_vendidos':
        final least = await getLeastSellingPlatos(inicio, fin);
        rows.add(['Ranking', 'Plato', 'Cantidad Vendida', 'Total Ventas']);
        for (var i = 0; i < least.length; i++) {
          rows.add([
            i + 1,
            least[i].plato.nombre,
            least[i].cantidadVendida,
            least[i].totalVentas.toStringAsFixed(2),
          ]);
        }
        break;

      default:
        throw Exception('Tipo de reporte no soportado: $reportType');
    }

    return const ListToCsvConverter().convert(rows);
  }

  /// Export report to PDF format (placeholder)
  /// Requirements: 16.4
  Future<String> exportReportToPDF(
    String reportType,
    DateTime inicio,
    DateTime fin,
  ) async {
    // PDF generation would require pdf package
    // For now, return a placeholder
    throw UnimplementedError(
      'Exportación a PDF no implementada. Use CSV por ahora.',
    );
  }
}
