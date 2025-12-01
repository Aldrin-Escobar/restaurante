import 'ingrediente.dart';
import 'promocion.dart';

class Plato {
  final int id;
  final String nombre;
  final String? descripcion;
  final double precioBase;
  final int categoriaId;
  final String? foto;
  final bool esActivo;
  final List<Ingrediente>? ingredientes;
  final Promocion? promocionActiva;

  Plato({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.precioBase,
    required this.categoriaId,
    this.foto,
    required this.esActivo,
    this.ingredientes,
    this.promocionActiva,
  });

  double get precioFinal {
    if (promocionActiva != null) {
      return calculateDiscountedPrice();
    }
    return precioBase;
  }

  double calculateDiscountedPrice() {
    if (promocionActiva == null) return precioBase;

    if (promocionActiva!.tipoDescuento == 'FIJO') {
      return precioBase - promocionActiva!.valorDescuento;
    } else if (promocionActiva!.tipoDescuento == 'PORCENTAJE') {
      return precioBase - (precioBase * promocionActiva!.valorDescuento / 100);
    }
    return precioBase;
  }

  factory Plato.fromJson(Map<String, dynamic> json) {
    return Plato(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      precioBase: (json['precio_base'] as num).toDouble(),
      categoriaId: json['categoria_id'] as int,
      foto: json['foto'] as String?,
      esActivo: json['es_activo'] as bool? ?? true,
      ingredientes: json['ingredientes'] != null
          ? (json['ingredientes'] as List)
                .map((i) => Ingrediente.fromJson(i as Map<String, dynamic>))
                .toList()
          : null,
      promocionActiva: json['promocion_activa'] != null
          ? Promocion.fromJson(json['promocion_activa'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio_base': precioBase,
      'categoria_id': categoriaId,
      'foto': foto,
      'es_activo': esActivo,
      'ingredientes': ingredientes?.map((i) => i.toJson()).toList(),
      'promocion_activa': promocionActiva?.toJson(),
    };
  }

  Plato copyWith({
    int? id,
    String? nombre,
    String? descripcion,
    double? precioBase,
    int? categoriaId,
    String? foto,
    bool? esActivo,
    List<Ingrediente>? ingredientes,
    Promocion? promocionActiva,
  }) {
    return Plato(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precioBase: precioBase ?? this.precioBase,
      categoriaId: categoriaId ?? this.categoriaId,
      foto: foto ?? this.foto,
      esActivo: esActivo ?? this.esActivo,
      ingredientes: ingredientes ?? this.ingredientes,
      promocionActiva: promocionActiva ?? this.promocionActiva,
    );
  }
}
