import 'plato.dart';

/// Model for plato sales data
class PlatoVentas {
  final Plato plato;
  final int cantidadVendida;
  final double totalVentas;

  PlatoVentas({
    required this.plato,
    required this.cantidadVendida,
    required this.totalVentas,
  });

  factory PlatoVentas.fromJson(Map<String, dynamic> json) {
    return PlatoVentas(
      plato: Plato.fromJson(json['plato'] ?? json),
      cantidadVendida: json['cantidad_vendida'] ?? 0,
      totalVentas: (json['total_ventas'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'plato': plato.toJson(),
      'cantidad_vendida': cantidadVendida,
      'total_ventas': totalVentas,
    };
  }

  PlatoVentas copyWith({
    Plato? plato,
    int? cantidadVendida,
    double? totalVentas,
  }) {
    return PlatoVentas(
      plato: plato ?? this.plato,
      cantidadVendida: cantidadVendida ?? this.cantidadVendida,
      totalVentas: totalVentas ?? this.totalVentas,
    );
  }
}
