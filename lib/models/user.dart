class User {
  final int id;
  final String nombre;
  final String? email;
  final String? telefono;
  final String rol;
  final Map<String, dynamic>? preferencias;
  final List<String>? alergias;

  User({
    required this.id,
    required this.nombre,
    this.email,
    this.telefono,
    required this.rol,
    this.preferencias,
    this.alergias,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      email: json['email'] as String?,
      telefono: json['telefono'] as String?,
      rol: json['rol'] as String,
      preferencias: json['preferencias'] as Map<String, dynamic>?,
      alergias: json['alergias'] != null
          ? List<String>.from(json['alergias'] as List)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'rol': rol,
      'preferencias': preferencias,
      'alergias': alergias,
    };
  }

  User copyWith({
    int? id,
    String? nombre,
    String? email,
    String? telefono,
    String? rol,
    Map<String, dynamic>? preferencias,
    List<String>? alergias,
  }) {
    return User(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      rol: rol ?? this.rol,
      preferencias: preferencias ?? this.preferencias,
      alergias: alergias ?? this.alergias,
    );
  }
}
