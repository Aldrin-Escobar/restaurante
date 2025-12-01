import 'plato.dart';

class PlatoDelDia {
  final int id;
  final Plato plato;
  final DateTime fecha;
  final double precio;
  final bool esEspecial;

  PlatoDelDia({
    required this.id,
    required this.plato,
    required this.fecha,
    required this.precio,
    required this.esEspecial,
  });

  factory PlatoDelDia.fromJson(Map<String, dynamic> json) {
    return PlatoDelDia(
      id: json['id'] as int,
      plato: json['plato'] != null
          ? Plato.fromJson(json['plato'] as Map<String, dynamic>)
          : Plato.fromJson(json), // fallback if plato data is at root level
      fecha: DateTime.parse(json['fecha'] as String),
      precio: (json['precio'] as num).toDouble(),
      esEspecial: json['es_especial'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plato': plato.toJson(),
      'fecha': fecha.toIso8601String(),
      'precio': precio,
      'es_especial': esEspecial,
    };
  }

  PlatoDelDia copyWith({
    int? id,
    Plato? plato,
    DateTime? fecha,
    double? precio,
    bool? esEspecial,
  }) {
    return PlatoDelDia(
      id: id ?? this.id,
      plato: plato ?? this.plato,
      fecha: fecha ?? this.fecha,
      precio: precio ?? this.precio,
      esEspecial: esEspecial ?? this.esEspecial,
    );
  }
}
