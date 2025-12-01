/// Model for sales report data
class VentasReport {
  final String periodo; // 'dia', 'semana', 'mes'
  final double totalVentas;
  final int numPedidos;
  final DateTime fechaInicio;
  final DateTime fechaFin;

  VentasReport({
    required this.periodo,
    required this.totalVentas,
    required this.numPedidos,
    required this.fechaInicio,
    required this.fechaFin,
  });

  factory VentasReport.fromJson(Map<String, dynamic> json) {
    return VentasReport(
      periodo: json['periodo'] ?? 'dia',
      totalVentas: (json['total_ventas'] ?? 0).toDouble(),
      numPedidos: json['num_pedidos'] ?? 0,
      fechaInicio: DateTime.parse(json['fecha_inicio']),
      fechaFin: DateTime.parse(json['fecha_fin']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'periodo': periodo,
      'total_ventas': totalVentas,
      'num_pedidos': numPedidos,
      'fecha_inicio': fechaInicio.toIso8601String(),
      'fecha_fin': fechaFin.toIso8601String(),
    };
  }

  VentasReport copyWith({
    String? periodo,
    double? totalVentas,
    int? numPedidos,
    DateTime? fechaInicio,
    DateTime? fechaFin,
  }) {
    return VentasReport(
      periodo: periodo ?? this.periodo,
      totalVentas: totalVentas ?? this.totalVentas,
      numPedidos: numPedidos ?? this.numPedidos,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      fechaFin: fechaFin ?? this.fechaFin,
    );
  }
}
