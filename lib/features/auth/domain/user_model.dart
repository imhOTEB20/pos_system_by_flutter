class Usuario {
  final int id;
  final String username;
  final String token;
  final String nombre;
  final String rol;
  final int idSucursal;
  final String nombreSucursal;


  Usuario({
    required this.id,
    required this.username,
    required this.token,
    required this.nombre,
    required this.rol,
    this.idSucursal = -1,
    this.nombreSucursal = 'Sin Sucursal',
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['idUsuario'] ?? 0,
      username: json['username'] ?? '',
      token: json['token'] ?? '',
      nombre: json['nombre'] ?? 'Usuario',
      rol: json['rol'] ?? 'Vendedor',
      idSucursal: json['idSucursal'] ?? -1,
      nombreSucursal: json['nombreSucursal'] ?? 'Sin Sucursal',
    );
  }
}