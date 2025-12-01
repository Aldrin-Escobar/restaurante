/// Mesa model representing a restaurant table
class Mesa {
  final int id;
  final String numero;
  final int capacidad;
  final bool esActiva;

  Mesa({
    required this.id,
    required this.numero,
    required this.capacidad,
    required this.esActiva,
  });

  factory Mesa.fromJson(Map<String, dynamic> json) {
    return Mesa(
      id: json['id'] as int,
      numero: json['numero'] as String,
      capacidad: json['capacidad'] as int,
      esActiva: json['es_activa'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'numero': numero,
      'capacidad': capacidad,
      'es_activa': esActiva,
    };
  }

  Mesa copyWith({int? id, String? numero, int? capacidad, bool? esActiva}) {
    return Mesa(
      id: id ?? this.id,
      numero: numero ?? this.numero,
      capacidad: capacidad ?? this.capacidad,
      esActiva: esActiva ?? this.esActiva,
    );
  }
}
