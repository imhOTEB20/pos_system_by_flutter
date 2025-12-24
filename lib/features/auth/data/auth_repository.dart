import 'package:dio/dio.dart';
import '../../../config/constants.dart';
import '../domain/user_model.dart';
import '../../../core/api/api_client.dart';

class AuthRepository {
  final Dio _dio = ApiClient().dio;

  Future<Usuario> login(String username, String password) async {
    try {
      final response = await _dio.post(
        AppConstants.loginEndpoint,
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return Usuario.fromJson(response.data);
      } else {
        throw Exception('Error en credenciales');
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? 'Error de conexión');
    }
  }
}