class Promocion {
  final int id;
  final String titulo;
  final String? descripcion;
  final String tipoDescuento;
  final double valorDescuento;
  final DateTime fechaInicio;
  final DateTime? fechaFin;
  final bool esActivo;

  Promocion({
    required this.id,
    required this.titulo,
    this.descripcion,
    required this.tipoDescuento,
    required this.valorDescuento,
    required this.fechaInicio,
    this.fechaFin,
    required this.esActivo,
  });

  factory Promocion.fromJson(Map<String, dynamic> json) {
    return Promocion(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      descripcion: json['descripcion'] as String?,
      tipoDescuento: json['tipo_descuento'] as String,
      valorDescuento: (json['valor_descuento'] as num).toDouble(),
      fechaInicio: DateTime.parse(json['fecha_inicio'] as String),
      fechaFin: json['fecha_fin'] != null
          ? DateTime.parse(json['fecha_fin'] as String)
          : null,
      esActivo: json['es_activo'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'tipo_descuento': tipoDescuento,
      'valor_descuento': valorDescuento,
      'fecha_inicio': fechaInicio.toIso8601String(),
      'fecha_fin': fechaFin?.toIso8601String(),
      'es_activo': esActivo,
    };
  }

  Promocion copyWith({
    int? id,
    String? titulo,
    String? descripcion,
    String? tipoDescuento,
    double? valorDescuento,
    DateTime? fechaInicio,
    DateTime? fechaFin,
    bool? esActivo,
  }) {
    return Promocion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      tipoDescuento: tipoDescuento ?? this.tipoDescuento,
      valorDescuento: valorDescuento ?? this.valorDescuento,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      fechaFin: fechaFin ?? this.fechaFin,
      esActivo: esActivo ?? this.esActivo,
    );
  }
}
