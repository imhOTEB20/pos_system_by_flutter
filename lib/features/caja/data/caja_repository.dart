import 'package:dio/dio.dart';
import '../../../../config/constants.dart';
import '../../../core/api/api_client.dart';
import '../domain/caja_model.dart';

class CajaRepository {
  final Dio _dio = ApiClient().dio;

  // Obtener cajas por sucursal
  Future<List<Caja>> getCajasBySucursal(int idSucursal) async {
    try {
      final response = await _dio.get('${AppConstants.baseUrl}/cajas/sucursal/$idSucursal');
      final List<dynamic> data = response.data;
      return data.map((e) => Caja.fromJson(e)).toList(); // Mapeamos la respuesta completa
    } catch (e) {
      throw Exception('Error al cargar cajas: $e');
    }
  }

  // Verificar si una caja específica está abierta
  Future<bool> isCajaAbierta(int idCaja) async {
    try {
      final response = await _dio.get('${AppConstants.baseUrl}/cajas/$idCaja/abierta');
      return response.data['data'] as bool;
    } catch (e) {
      throw Exception('Error al verificar estado de caja');
    }
  }

  // Realizar Cierre
  Future<MovimientoCaja> cerrarCaja(int idCaja, int idUsuario, double montoFinal, String observaciones) async {
    try {
      final response = await _dio.post('${AppConstants.baseUrl}/cajas/$idCaja/cierre', data: {
        'idCaja': idCaja,
        'idUsuario': idUsuario,
        'montoFinal': montoFinal,
        'observaciones': observaciones
      });
      return MovimientoCaja.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al cerrar la caja: ${e.toString()}');
    }
  }

  // Realizar Apertura
  Future<MovimientoCaja> abrirCaja(int idCaja, int idUsuario, double montoInicial, String observaciones) async {
    try {
      final response = await _dio.post('${AppConstants.baseUrl}/cajas/$idCaja/apertura', data: {
        'idCaja': idCaja,
        'idUsuario': idUsuario,
        'montoInicial': montoInicial,
        'observaciones': observaciones
      });
      return MovimientoCaja.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al abrir la caja: ${e.toString()}');
    }
  }

  // Crear Caja (Admin)
  Future<void> crearCaja(String numero, String descripcion, int idSucursal) async {
    try {
      await _dio.post('${AppConstants.baseUrl}/cajas', data: {
        'numeroCaja': numero,
        'descripcion': descripcion,
        'idSucursal': idSucursal,
        'activo': true
      });
    } catch (e) {
      throw Exception('Error al crear caja: $e');
    }
  }

  // Editar Caja (Admin)
  Future<void> editarCaja(int idCaja, String numero, String descripcion, int idSucursal, bool activo) async {
    try {
      await _dio.put('${AppConstants.baseUrl}/cajas/$idCaja', data: {
        'numeroCaja': numero,
        'descripcion': descripcion,
        'idSucursal': idSucursal,
        'activo': activo
      });
    } catch (e) {
      throw Exception('Error al editar caja: $e');
    }
  }

  // Eliminar Caja (Admin - Soft Delete via endpoint específico si existiera, o delete estándar)
  Future<void> eliminarCaja(int idCaja) async {
    try {
      await _dio.delete('${AppConstants.baseUrl}/cajas/$idCaja');
    } catch (e) {
      throw Exception('Error al eliminar caja: $e');
    }
  }
}