import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../repositories/reports_repository.dart';
import '../../models/ventas_report.dart';
import '../../models/plato_ventas.dart';
import '../../models/promocion_efectividad.dart';
import '../../models/margen_plato.dart';
import 'supabase_provider.dart';

/// Provider for ReportsRepository
final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  return ReportsRepository(ref.read(supabaseServiceProvider));
});

/// Date range parameter for reports
class DateRange {
  final DateTime inicio;
  final DateTime fin;
  final String periodo;

  DateRange({required this.inicio, required this.fin, this.periodo = 'custom'});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateRange &&
          runtimeType == other.runtimeType &&
          inicio == other.inicio &&
          fin == other.fin &&
          periodo == other.periodo;

  @override
  int get hashCode => inicio.hashCode ^ fin.hashCode ^ periodo.hashCode;
}

/// Provider for sales report with date range
final salesReportProvider = FutureProvider.family<VentasReport, DateRange>((
  ref,
  range,
) {
  return ref
      .watch(reportsRepositoryProvider)
      .getSalesReport(range.inicio, range.fin, range.periodo);
});

/// Provider for sales by plato with date range
final salesByPlatoProvider =
    FutureProvider.family<List<PlatoVentas>, DateRange>((ref, range) {
      return ref
          .watch(reportsRepositoryProvider)
          .getSalesByPlato(range.inicio, range.fin);
    });

/// Provider for sales by promotion with date range
final salesByPromotionProvider =
    FutureProvider.family<List<PromocionEfectividad>, DateRange>((ref, range) {
      return ref
          .watch(reportsRepositoryProvider)
          .getSalesByPromotion(range.inicio, range.fin);
    });

/// Provider for margin by plato with date range
final marginByPlatoProvider =
    FutureProvider.family<List<MargenPlato>, DateRange>((ref, range) {
      return ref
          .watch(reportsRepositoryProvider)
          .getMarginByPlato(range.inicio, range.fin);
    });

/// Provider for top selling platos with date range
final topSellingPlatosProvider =
    FutureProvider.family<List<PlatoVentas>, DateRange>((ref, range) {
      return ref
          .watch(reportsRepositoryProvider)
          .getTopSellingPlatos(range.inicio, range.fin);
    });

/// Provider for least selling platos with date range
final leastSellingPlatosProvider =
    FutureProvider.family<List<PlatoVentas>, DateRange>((ref, range) {
      return ref
          .watch(reportsRepositoryProvider)
          .getLeastSellingPlatos(range.inicio, range.fin);
    });
