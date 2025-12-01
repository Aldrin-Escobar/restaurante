import 'pedido_detalle.dart';

class Pedido {
  final int id;
  final int clienteId;
  final int? reservaId;
  final int? mesaId; // From reserva join
  final String tipo;
  final String estado;
  final double totalBruto;
  final double descuentoTotal;
  final double totalNeto;
  final DateTime creadoEn;
  final int? atendidoPor;
  final int? cocinaResponsable;
  final List<PedidoDetalle>? detalles;

  Pedido({
    required this.id,
    required this.clienteId,
    this.reservaId,
    this.mesaId,
    required this.tipo,
    required this.estado,
    required this.totalBruto,
    required this.descuentoTotal,
    required this.totalNeto,
    required this.creadoEn,
    this.atendidoPor,
    this.cocinaResponsable,
    this.detalles,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    // Handle nested reserva data if present
    int? mesaId = json['mesa_id'] as int?;
    if (mesaId == null && json['reservas'] != null) {
      mesaId = json['reservas']['mesa_id'] as int?;
    }

    return Pedido(
      id: json['id'] as int,
      clienteId: json['cliente_id'] as int,
      reservaId: json['reserva_id'] as int?,
      mesaId: mesaId,
      tipo: json['tipo'] as String,
      estado: json['estado'] as String,
      totalBruto: (json['total_bruto'] as num).toDouble(),
      descuentoTotal: (json['descuento_total'] as num).toDouble(),
      totalNeto: (json['total_neto'] as num).toDouble(),
      creadoEn: DateTime.parse(json['creado_en'] as String),
      atendidoPor: json['atendido_por'] as int?,
      cocinaResponsable: json['cocina_responsable'] as int?,
      detalles: json['detalles'] != null
          ? (json['detalles'] as List)
                .map((d) => PedidoDetalle.fromJson(d as Map<String, dynamic>))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'reserva_id': reservaId,
      'mesa_id': mesaId,
      'tipo': tipo,
      'estado': estado,
      'total_bruto': totalBruto,
      'descuento_total': descuentoTotal,
      'total_neto': totalNeto,
      'creado_en': creadoEn.toIso8601String(),
      'atendido_por': atendidoPor,
      'cocina_responsable': cocinaResponsable,
      'detalles': detalles?.map((d) => d.toJson()).toList(),
    };
  }

  Pedido copyWith({
    int? id,
    int? clienteId,
    int? reservaId,
    int? mesaId,
    String? tipo,
    String? estado,
    double? totalBruto,
    double? descuentoTotal,
    double? totalNeto,
    DateTime? creadoEn,
    int? atendidoPor,
    int? cocinaResponsable,
    List<PedidoDetalle>? detalles,
  }) {
    return Pedido(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      reservaId: reservaId ?? this.reservaId,
      mesaId: mesaId ?? this.mesaId,
      tipo: tipo ?? this.tipo,
      estado: estado ?? this.estado,
      totalBruto: totalBruto ?? this.totalBruto,
      descuentoTotal: descuentoTotal ?? this.descuentoTotal,
      totalNeto: totalNeto ?? this.totalNeto,
      creadoEn: creadoEn ?? this.creadoEn,
      atendidoPor: atendidoPor ?? this.atendidoPor,
      cocinaResponsable: cocinaResponsable ?? this.cocinaResponsable,
      detalles: detalles ?? this.detalles,
    );
  }
}
