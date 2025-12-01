class Reserva {
  final int id;
  final int clienteId;
  final int? mesaId;
  final DateTime fechaHora;
  final int? numPersonas;
  final String tipo;
  final String estado;
  final String? notas;
  final String? codigoConfirmacion;

  Reserva({
    required this.id,
    required this.clienteId,
    this.mesaId,
    required this.fechaHora,
    this.numPersonas,
    required this.tipo,
    required this.estado,
    this.notas,
    this.codigoConfirmacion,
  });

  factory Reserva.fromJson(Map<String, dynamic> json) {
    return Reserva(
      id: json['id'] as int,
      clienteId: json['cliente_id'] as int,
      mesaId: json['mesa_id'] as int?,
      fechaHora: DateTime.parse(json['fecha_hora'] as String),
      numPersonas: json['num_personas'] as int?,
      tipo: json['tipo'] as String,
      estado: json['estado'] as String,
      notas: json['notas'] as String?,
      codigoConfirmacion: json['codigo_confirmacion'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'mesa_id': mesaId,
      'fecha_hora': fechaHora.toIso8601String(),
      'num_personas': numPersonas,
      'tipo': tipo,
      'estado': estado,
      'notas': notas,
      'codigo_confirmacion': codigoConfirmacion,
    };
  }

  Reserva copyWith({
    int? id,
    int? clienteId,
    int? mesaId,
    DateTime? fechaHora,
    int? numPersonas,
    String? tipo,
    String? estado,
    String? notas,
    String? codigoConfirmacion,
  }) {
    return Reserva(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      mesaId: mesaId ?? this.mesaId,
      fechaHora: fechaHora ?? this.fechaHora,
      numPersonas: numPersonas ?? this.numPersonas,
      tipo: tipo ?? this.tipo,
      estado: estado ?? this.estado,
      notas: notas ?? this.notas,
      codigoConfirmacion: codigoConfirmacion ?? this.codigoConfirmacion,
    );
  }
}
