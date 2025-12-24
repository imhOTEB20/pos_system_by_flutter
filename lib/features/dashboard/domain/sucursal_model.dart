class Sucursal {
  final int id;
  final String nombre;
  final String direccion;
  final String? telefono;
  final String? email;
  final bool activo;

  Sucursal({
    required this.id,
    required this.nombre,
    required this.direccion,
    this.telefono,
    this.email,
    this.activo = true,
  });

  factory Sucursal.fromJson(Map<String, dynamic> json) {
    return Sucursal(
      id: json['idSucursal'] ?? 0,
      nombre: json['nombre'] ?? 'Sin Nombre',
      direccion: json['direccion'] ?? '',
      telefono: json['telefono'],
      email: json['email'],
      activo: json['activo'] ?? true,
    );
  }

  // Útil para enviar datos si fuera necesario
  Map<String, dynamic> toJson() {
    return {
      'idSucursal': id,
      'nombre': nombre,
      'direccion': direccion,
      'telefono': telefono,
      'email': email,
      'activo': activo,
    };
  }
}