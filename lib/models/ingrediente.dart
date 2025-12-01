class Ingrediente {
  final int id;
  final String nombre;
  final String unidadMedida;
  final double costoUnitario;

  Ingrediente({
    required this.id,
    required this.nombre,
    required this.unidadMedida,
    required this.costoUnitario,
  });

  factory Ingrediente.fromJson(Map<String, dynamic> json) {
    return Ingrediente(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      unidadMedida: json['unidad_medida'] as String,
      costoUnitario: (json['costo_unitario'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'unidad_medida': unidadMedida,
      'costo_unitario': costoUnitario,
    };
  }

  Ingrediente copyWith({
    int? id,
    String? nombre,
    String? unidadMedida,
    double? costoUnitario,
  }) {
    return Ingrediente(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      unidadMedida: unidadMedida ?? this.unidadMedida,
      costoUnitario: costoUnitario ?? this.costoUnitario,
    );
  }
}
