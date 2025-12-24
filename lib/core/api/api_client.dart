import 'package:dio/dio.dart';
import '../../config/constants.dart';
import '../utils/storage_service.dart';
import '../utils/loader_controller.dart'; // <--- Importar

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  
  late final Dio _dio;

  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          LoaderController().show(); // <--- MOSTRAR CARGANDO
          
          final token = await StorageService().getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          LoaderController().hide(); // <--- OCULTAR
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          LoaderController().hide(); // <--- OCULTAR EN ERROR TAMBIÉN
          
          if (e.response?.statusCode == 401) {
             print("Token expirado");
          }
          return handler.next(e);
        },
      ),
    );
  }

  Dio get dio => _dio;
}