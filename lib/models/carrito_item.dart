import 'plato.dart';

class CarritoItem {
  final Plato plato;
  int cantidad;

  CarritoItem({required this.plato, required this.cantidad});

  double get subtotal => plato.precioFinal * cantidad;

  factory CarritoItem.fromJson(Map<String, dynamic> json) {
    return CarritoItem(
      plato: Plato.fromJson(json['plato'] as Map<String, dynamic>),
      cantidad: json['cantidad'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {'plato': plato.toJson(), 'cantidad': cantidad};
  }

  CarritoItem copyWith({Plato? plato, int? cantidad}) {
    return CarritoItem(
      plato: plato ?? this.plato,
      cantidad: cantidad ?? this.cantidad,
    );
  }
}
