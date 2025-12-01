class PedidoDetalle {
  final int id;
  final int pedidoId;
  final int platoId;
  final String? platoNombre; // Added to show plato name
  final int cantidad;
  final double precioUnitario;
  final double? costoUnitario;
  final double subtotal;

  PedidoDetalle({
    required this.id,
    required this.pedidoId,
    required this.platoId,
    this.platoNombre,
    required this.cantidad,
    required this.precioUnitario,
    this.costoUnitario,
    required this.subtotal,
  });

  factory PedidoDetalle.fromJson(Map<String, dynamic> json) {
    // Handle nested platos data if present
    String? nombre;
    if (json['platos'] != null && json['platos'] is Map) {
      nombre = json['platos']['nombre'] as String?;
    }

    return PedidoDetalle(
      id: json['id'] as int,
      pedidoId: json['pedido_id'] as int,
      platoId: json['plato_id'] as int,
      platoNombre: nombre,
      cantidad: json['cantidad'] as int,
      precioUnitario: (json['precio_unitario'] as num).toDouble(),
      costoUnitario: json['costo_unitario'] != null
          ? (json['costo_unitario'] as num).toDouble()
          : null,
      subtotal: (json['subtotal'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pedido_id': pedidoId,
      'plato_id': platoId,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'costo_unitario': costoUnitario,
      'subtotal': subtotal,
    };
  }

  PedidoDetalle copyWith({
    int? id,
    int? pedidoId,
    int? platoId,
    String? platoNombre,
    int? cantidad,
    double? precioUnitario,
    double? costoUnitario,
    double? subtotal,
  }) {
    return PedidoDetalle(
      id: id ?? this.id,
      pedidoId: pedidoId ?? this.pedidoId,
      platoId: platoId ?? this.platoId,
      platoNombre: platoNombre ?? this.platoNombre,
      cantidad: cantidad ?? this.cantidad,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      costoUnitario: costoUnitario ?? this.costoUnitario,
      subtotal: subtotal ?? this.subtotal,
    );
  }
}
