import 'package:dio/dio.dart';
import '../../../../config/constants.dart';
import '../../../core/api/api_client.dart';
import '../domain/sucursal_model.dart';

class SucursalRepository {
  final Dio _dio = ApiClient().dio;

  Future<List<Sucursal>> getSucursales() async {
    try {
      final response = await _dio.get('${AppConstants.baseUrl}/sucursales');
      final List<dynamic> content = response.data['content']; 
      return content.map((e) => Sucursal.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Error al cargar sucursales: $e');
    }
  }

  Future<Sucursal> getSucursalById(int id) async {
    try {
      final response = await _dio.get('${AppConstants.baseUrl}/sucursales/$id');
      return Sucursal.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al obtener la sucursal asignada');
    }
  }

  // UPDATED: Ahora acepta telefono e email
  Future<Sucursal> crearSucursalInicial(String nombre, String direccion, String telefono, String email) async {
    try {
      // 1. Crear Sucursal
      final responseSuc = await _dio.post('${AppConstants.baseUrl}/sucursales', data: {
        'nombre': nombre,
        'direccion': direccion,
        'telefono': telefono,
        'email': email,
        'activo': true
      });
      
      final nuevaSucursal = Sucursal.fromJson(responseSuc.data);

      // 2. Crear Caja 1 automáticamente
      await _dio.post('${AppConstants.baseUrl}/cajas', data: {
        'numeroCaja': 'Caja 01',
        'idSucursal': nuevaSucursal.id,
        'descripcion': 'Caja Principal', // <--- Confirmado
        'activo': true
      });

      return nuevaSucursal;
    } catch (e) {
      throw Exception('Error al crear infraestructura inicial: $e');
    }
  }

  // NUEVO: Método para activar/desactivar (Toggle)
  Future<void> cambiarEstadoSucursal(Sucursal sucursal) async {
    try {
       // Asumiendo un endpoint PATCH o PUT para actualizar solo el estado
       // Si tu API requiere enviar todo el objeto, avísame para ajustarlo.
       await _dio.patch('${AppConstants.baseUrl}/sucursales/${sucursal.id}/${sucursal.activo ? 'desactivar' : 'activar'}');
    } catch (e) {
       throw Exception('No se pudo cambiar el estado de la sucursal');
    }
  }

  Future<void> eliminarSucursal(int id) async {
    try {
       await _dio.delete('${AppConstants.baseUrl}/sucursales/$id');
    } catch (e) {
       throw Exception('No se pudo eliminar la sucursal.');
    }
  }

  Future<void> updateSucursal(Sucursal sucursal) async {
    try {
      await _dio.put('${AppConstants.baseUrl}/sucursales/${sucursal.id}', data: {
        'nombre': sucursal.nombre,
        'direccion': sucursal.direccion,
        'telefono': sucursal.telefono,
        'email': sucursal.email,
        'activo': sucursal.activo // Mantenemos el estado que tenía
      });
    } catch (e) {
      throw Exception('Error al actualizar la sucursal: $e');
    }
  }
}