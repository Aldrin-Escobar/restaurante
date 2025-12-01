import 'promocion.dart';

/// Model for promotion effectiveness data
class PromocionEfectividad {
  final Promocion promocion;
  final int numPedidos;
  final double descuentoTotal;

  PromocionEfectividad({
    required this.promocion,
    required this.numPedidos,
    required this.descuentoTotal,
  });

  factory PromocionEfectividad.fromJson(Map<String, dynamic> json) {
    return PromocionEfectividad(
      promocion: Promocion.fromJson(json['promocion'] ?? json),
      numPedidos: json['num_pedidos'] ?? 0,
      descuentoTotal: (json['descuento_total'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'promocion': promocion.toJson(),
      'num_pedidos': numPedidos,
      'descuento_total': descuentoTotal,
    };
  }

  PromocionEfectividad copyWith({
    Promocion? promocion,
    int? numPedidos,
    double? descuentoTotal,
  }) {
    return PromocionEfectividad(
      promocion: promocion ?? this.promocion,
      numPedidos: numPedidos ?? this.numPedidos,
      descuentoTotal: descuentoTotal ?? this.descuentoTotal,
    );
  }
}
