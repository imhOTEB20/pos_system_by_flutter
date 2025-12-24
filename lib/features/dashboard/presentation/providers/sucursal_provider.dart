import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/sucursal_repository.dart';
import '../../domain/sucursal_model.dart';
import '../../../auth/domain/user_model.dart';

class SucursalState {
  final List<Sucursal> sucursales;
  final Sucursal? sucursalActual;
  final bool isLoading;
  final String? error;
  
  // NUEVO: Control del filtro UI
  final bool mostrarSoloActivos; 

  SucursalState({
    this.sucursales = const [], 
    this.sucursalActual, 
    this.isLoading = false,
    this.error,
    this.mostrarSoloActivos = true, // Por defecto true
  });

  SucursalState copyWith({
    List<Sucursal>? sucursales,
    Sucursal? sucursalActual,
    bool? isLoading,
    String? error,
    bool? mostrarSoloActivos,
    bool limpiarSeleccion = false, // <--- NUEVO PARÁMETRO
  }) {
    return SucursalState(
      sucursales: sucursales ?? this.sucursales,
      // LÓGICA CORREGIDA: Si limpiarSeleccion es true, forzamos null. 
      // Si no, usamos la lógica estándar.
      sucursalActual: limpiarSeleccion ? null : (sucursalActual ?? this.sucursalActual),
      isLoading: isLoading ?? this.isLoading,
      error: error,
      mostrarSoloActivos: mostrarSoloActivos ?? this.mostrarSoloActivos,
    );
  }
  
  // Getter útil para la UI
  List<Sucursal> get listaFiltrada {
    if (mostrarSoloActivos) {
      return sucursales.where((s) => s.activo).toList();
    }
    return sucursales;
  }
}

class SucursalNotifier extends Notifier<SucursalState> {
  final _repo = SucursalRepository();

  @override
  SucursalState build() => SucursalState();

  Future<void> inicializar(Usuario usuario) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final esAdmin = usuario.rol.toUpperCase().contains('ADMIN');
      if (esAdmin) {
        final lista = await _repo.getSucursales();
        state = state.copyWith(sucursales: lista, sucursalActual: null, isLoading: false);
      } else {
        if (usuario.idSucursal > 0) {
           final sucursalAsignada = await _repo.getSucursalById(usuario.idSucursal);
           state = state.copyWith(sucursalActual: sucursalAsignada, isLoading: false);
        } else {
           state = state.copyWith(isLoading: false, error: 'Sin sucursal asignada');
        }
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void seleccionarSucursal(Sucursal sucursal) {
    state = state.copyWith(sucursalActual: sucursal);
  }

  // UPDATED: Nuevos parámetros
  Future<void> crearNueva(String nombre, String direccion, String telefono, String email) async {
    state = state.copyWith(isLoading: true);
    try {
      final nueva = await _repo.crearSucursalInicial(nombre, direccion, telefono, email);
      final lista = await _repo.getSucursales();
      state = state.copyWith(sucursales: lista, sucursalActual: nueva, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
  
  // NUEVO: Toggle Filtro
  void toggleFiltroActivos(bool valor) {
    state = state.copyWith(mostrarSoloActivos: valor);
  }

  // NUEVO: Toggle Estado API
  Future<void> cambiarEstado(Sucursal sucursal) async {
    try {
      // 1. Llamada API
      await _repo.cambiarEstadoSucursal(sucursal);
      
      // 2. Recarga Lista
      final lista = await _repo.getSucursales();

      // 3. Verificación
      Sucursal? nuevaActual = state.sucursalActual;
      bool seDebeLimpiar = false; // Bandera auxiliar

      if (state.sucursalActual?.id == sucursal.id) {
         // Si era activa y la estamos desactivando (la UI manda el estado viejo 'activo=true')
         if (sucursal.activo) {
            seDebeLimpiar = true; // Marcamos para limpieza
         }
      } 
      
      // Si no limpiamos, intentamos actualizar los datos de la sucursal seleccionada con los frescos
      if (!seDebeLimpiar && nuevaActual != null) {
         nuevaActual = lista.firstWhere((s) => s.id == nuevaActual!.id, orElse: () => nuevaActual!);
      }

      // 4. Actualizamos el estado usando el nuevo parámetro
      state = state.copyWith(
        sucursales: lista, 
        sucursalActual: nuevaActual, 
        limpiarSeleccion: seDebeLimpiar, // <--- AQUÍ LA MAGIA
        isLoading: false
      );
      
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> editarSucursal(Sucursal editada) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.updateSucursal(editada);
      final lista = await _repo.getSucursales();
      
      // Si editamos la sucursal actual (ej: cambio de nombre), actualizamos la referencia
      Sucursal? actual = state.sucursalActual;
      if (actual?.id == editada.id) {
        actual = lista.firstWhere((s) => s.id == editada.id);
      }
      
      state = state.copyWith(sucursales: lista, sucursalActual: actual, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
  
  Future<void> eliminarSucursal(int id) async {
     state = state.copyWith(isLoading: true);
     try {
       await _repo.eliminarSucursal(id);
       final lista = await _repo.getSucursales();
       Sucursal? actual = state.sucursalActual;
       if (actual?.id == id) actual = null;
       state = state.copyWith(sucursales: lista, sucursalActual: actual, isLoading: false);
     } catch (e) {
       state = state.copyWith(isLoading: false, error: e.toString());
       rethrow;
     }
  }
  
  void limpiar() {
    state = SucursalState();
  }
}

final sucursalProvider = NotifierProvider<SucursalNotifier, SucursalState>(SucursalNotifier.new);