class StockIngrediente {
  final int id;
  final int ingredienteId;
  final double cantidadActual;
  final double stockMinimo;
  final int? actualizadoPor;
  final DateTime actualizadoEn;

  StockIngrediente({
    required this.id,
    required this.ingredienteId,
    required this.cantidadActual,
    required this.stockMinimo,
    this.actualizadoPor,
    required this.actualizadoEn,
  });

  factory StockIngrediente.fromJson(Map<String, dynamic> json) {
    return StockIngrediente(
      id: json['id'] as int,
      ingredienteId: json['ingrediente_id'] as int,
      cantidadActual: (json['cantidad_actual'] as num).toDouble(),
      stockMinimo: (json['stock_minimo'] as num).toDouble(),
      actualizadoPor: json['actualizado_por'] as int?,
      actualizadoEn: DateTime.parse(json['actualizado_en'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ingrediente_id': ingredienteId,
      'cantidad_actual': cantidadActual,
      'stock_minimo': stockMinimo,
      'actualizado_por': actualizadoPor,
      'actualizado_en': actualizadoEn.toIso8601String(),
    };
  }

  StockIngrediente copyWith({
    int? id,
    int? ingredienteId,
    double? cantidadActual,
    double? stockMinimo,
    int? actualizadoPor,
    DateTime? actualizadoEn,
  }) {
    return StockIngrediente(
      id: id ?? this.id,
      ingredienteId: ingredienteId ?? this.ingredienteId,
      cantidadActual: cantidadActual ?? this.cantidadActual,
      stockMinimo: stockMinimo ?? this.stockMinimo,
      actualizadoPor: actualizadoPor ?? this.actualizadoPor,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    );
  }
}

/// Model for ingrediente combined with stock info (for display)
class IngredienteConStock {
  final int ingredienteId;
  final String nombre;
  final String unidadMedida;
  final double costoUnitario;
  final double cantidadActual;
  final double stockMinimo;
  final int? stockId;

  IngredienteConStock({
    required this.ingredienteId,
    required this.nombre,
    required this.unidadMedida,
    required this.costoUnitario,
    required this.cantidadActual,
    required this.stockMinimo,
    this.stockId,
  });

  bool get isLowStock => cantidadActual <= stockMinimo;

  factory IngredienteConStock.fromJson(Map<String, dynamic> json) {
    final stockData = json['stock_ingrediente'] as List?;

    double cantidadActual = 0;
    double stockMinimo = 10;
    int? stockId;

    if (stockData != null && stockData.isNotEmpty) {
      final stock = stockData.first as Map<String, dynamic>;
      cantidadActual = (stock['cantidad_actual'] as num?)?.toDouble() ?? 0;
      stockMinimo = (stock['stock_minimo'] as num?)?.toDouble() ?? 10;
      stockId = stock['id'] as int?;
    }

    return IngredienteConStock(
      ingredienteId: json['id'] as int,
      nombre: json['nombre'] as String,
      unidadMedida: json['unidad_medida'] as String,
      costoUnitario: (json['costo_unitario'] as num).toDouble(),
      cantidadActual: cantidadActual,
      stockMinimo: stockMinimo,
      stockId: stockId,
    );
  }
}
