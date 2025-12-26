class Caja {
  final int id;
  final String numeroCaja;
  final int idSucursal;
  final String nombreSucursal;
  final String descripcion;
  final bool activo;
  final double saldoActual;
  final String? fechaCreacion;
  
  // NUEVO CAMPO
  final bool abierta; 

  Caja({
    required this.id,
    required this.numeroCaja,
    required this.idSucursal,
    required this.nombreSucursal,
    required this.descripcion,
    required this.activo,
    required this.saldoActual,
    this.fechaCreacion,
    this.abierta = false, // Por defecto cerrada
  });

  factory Caja.fromJson(Map<String, dynamic> json) {
    return Caja(
      id: json['idCaja'] ?? 0,
      numeroCaja: json['numeroCaja'] ?? '',
      idSucursal: json['idSucursal'] ?? 0,
      nombreSucursal: json['nombreSucursal'] ?? '',
      descripcion: json['descripcion'] ?? '',
      activo: json['activo'] ?? true,
      saldoActual: (json['saldoActual'] ?? 0).toDouble(),
      fechaCreacion: json['fechaCreacion'],
      
      // Mapeamos el nuevo campo. 
      // Si el backend manda 'estado': 'ABIERTA', ajusta esta lógica. 
      // Aquí asumo que manda un booleano 'abierta'.
      abierta: json['abierta'] ?? false, 
    );
  }
}

// Modelo para la respuesta de Apertura/Cierre/Movimiento
class MovimientoCaja {
  final int id;
  final int idCaja;
  final String tipoMovimiento; // APERTURA, CIERRE, etc.
  final double montoIngreso;
  final double montoEgreso;
  final double saldoActual;
  final String fechaHora;

  MovimientoCaja({
    required this.id,
    required this.idCaja,
    required this.tipoMovimiento,
    required this.montoIngreso,
    required this.montoEgreso,
    required this.saldoActual,
    required this.fechaHora,
  });

  factory MovimientoCaja.fromJson(Map<String, dynamic> json) {
    return MovimientoCaja(
      id: json['idMovimiento'] ?? 0,
      idCaja: json['idCaja'] ?? 0,
      tipoMovimiento: json['tipoMovimiento'] ?? '',
      montoIngreso: (json['montoIngreso'] ?? 0).toDouble(),
      montoEgreso: (json['montoEgreso'] ?? 0).toDouble(),
      saldoActual: (json['saldoActual'] ?? 0).toDouble(),
      fechaHora: json['fechaHora'] ?? '',
    );
  }
}