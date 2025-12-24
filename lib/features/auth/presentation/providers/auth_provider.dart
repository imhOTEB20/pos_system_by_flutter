import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/auth_repository.dart';
import '../../domain/user_model.dart';
import '../../../../core/utils/storage_service.dart';

// 1. Provider para el Repositorio (Inyección de Dependencias Limpia)
// Esto permite que el repositorio sea accesible dentro del Notifier
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

// 2. Estado de Autenticación (El modelo de datos)
class AuthState {
  final Usuario? usuario;
  final bool isLoading;
  final String? errorMessage;

  AuthState({this.usuario, this.isLoading = false, this.errorMessage});

  bool get isAuthenticated => usuario != null;

  AuthState copyWith({Usuario? usuario, bool? isLoading, String? errorMessage}) {
    return AuthState(
      usuario: usuario ?? this.usuario,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

// 3. Notifier (Actualizado al estándar Riverpod 2.0)
// Ya no extendemos StateNotifier, sino "Notifier"
class AuthNotifier extends Notifier<AuthState> {
  
  @override
  AuthState build() {
    // El método build reemplaza al constructor para inicializar el estado
    return AuthState();
  }

  Future<void> login(String username, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    try {
      final repository = ref.read(authRepositoryProvider);
      final usuario = await repository.login(username, password);
      
      // NUEVO: Guardar el token en persistencia
      await StorageService().setToken(usuario.token);
      
      state = state.copyWith(usuario: usuario, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // Actualiza también el logout para borrar el token
  Future<void> logout() async {
    await StorageService().removeToken();
    state = AuthState();
  }
}

// 4. El Provider Global (Actualizado a NotifierProvider)
final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);