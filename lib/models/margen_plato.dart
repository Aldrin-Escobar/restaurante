import 'plato.dart';

/// Model for plato margin data
class MargenPlato {
  final Plato plato;
  final int cantidadVendida;
  final double margenTotal;
  final double margenUnitario;

  MargenPlato({
    required this.plato,
    required this.cantidadVendida,
    required this.margenTotal,
    required this.margenUnitario,
  });

  factory MargenPlato.fromJson(Map<String, dynamic> json) {
    return MargenPlato(
      plato: Plato.fromJson(json['plato'] ?? json),
      cantidadVendida: json['cantidad_vendida'] ?? 0,
      margenTotal: (json['margen_total'] ?? 0).toDouble(),
      margenUnitario: (json['margen_unitario'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'plato': plato.toJson(),
      'cantidad_vendida': cantidadVendida,
      'margen_total': margenTotal,
      'margen_unitario': margenUnitario,
    };
  }

  MargenPlato copyWith({
    Plato? plato,
    int? cantidadVendida,
    double? margenTotal,
    double? margenUnitario,
  }) {
    return MargenPlato(
      plato: plato ?? this.plato,
      cantidadVendida: cantidadVendida ?? this.cantidadVendida,
      margenTotal: margenTotal ?? this.margenTotal,
      margenUnitario: margenUnitario ?? this.margenUnitario,
    );
  }
}
