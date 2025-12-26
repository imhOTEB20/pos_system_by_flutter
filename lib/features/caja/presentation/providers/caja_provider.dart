import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/caja_repository.dart';
import '../../domain/caja_model.dart';

class CajaState {
  final List<Caja> cajas;
  final Caja? cajaSeleccionada;
  final bool isCajaAbierta; // Estado crucial para la UI de Ventas
  final bool isLoading;
  final String? error;

  CajaState({
    this.cajas = const [],
    this.cajaSeleccionada,
    this.isCajaAbierta = false,
    this.isLoading = false,
    this.error,
  });

  CajaState copyWith({
    List<Caja>? cajas,
    Caja? cajaSeleccionada,
    bool? isCajaAbierta,
    bool? isLoading,
    String? error,
  }) {
    return CajaState(
      cajas: cajas ?? this.cajas,
      cajaSeleccionada: cajaSeleccionada ?? this.cajaSeleccionada,
      isCajaAbierta: isCajaAbierta ?? this.isCajaAbierta,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CajaNotifier extends Notifier<CajaState> {
  final _repo = CajaRepository();

  @override
  CajaState build() => CajaState();

  // Cargar las cajas de la sucursal actual
  Future<void> cargarCajasPorSucursal(int idSucursal) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final lista = await _repo.getCajasBySucursal(idSucursal);
      state = state.copyWith(cajas: lista, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Intentar seleccionar una caja para trabajar
  Future<void> seleccionarCaja(Caja caja) async {
    state = state.copyWith(isLoading: true);
    try {
      // 1. Verificamos en el API si está abierta realmente
      final estaAbierta = await _repo.isCajaAbierta(caja.id);
      
      // 2. Si está abierta, la seleccionamos y habilitamos el modo Venta
      // Si está cerrada, solo la seleccionamos (la UI pedirá abrirla)
      state = state.copyWith(
        cajaSeleccionada: caja,
        isCajaAbierta: estaAbierta,
        isLoading: false
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Acción de Abrir Caja
  Future<void> abrirCaja(int idUsuario, double montoInicial) async {
    if (state.cajaSeleccionada == null) return;
    
    state = state.copyWith(isLoading: true);
    try {
      await _repo.abrirCaja(
        state.cajaSeleccionada!.id, 
        idUsuario, 
        montoInicial, 
        'Apertura de caja por usuario #$idUsuario'
      );
      
      // Éxito: La caja ahora está abierta y lista para vender
      state = state.copyWith(isCajaAbierta: true, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
  // Acción de Cerrar Caja
  Future<void> cerrarCaja(int idUsuario, double montoFinal, String observaciones) async {
    if (state.cajaSeleccionada == null) return;
    
    state = state.copyWith(isLoading: true);
    try {
      await _repo.cerrarCaja(
        state.cajaSeleccionada!.id, 
        idUsuario, 
        montoFinal, 
        observaciones
      );
      
      // Éxito: La caja se cierra. 
      // Limpiamos la selección y el flag de abierta para volver a la lista de cajas.
      state = state.copyWith(isCajaAbierta: false, cajaSeleccionada: null, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> crearCaja(String numero, String descripcion, int idSucursal) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.crearCaja(numero, descripcion, idSucursal);
      await cargarCajasPorSucursal(idSucursal); // Recargar lista
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> editarCaja(int idCaja, String numero, String descripcion, int idSucursal, bool activo) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.editarCaja(idCaja, numero, descripcion, idSucursal, activo);
      await cargarCajasPorSucursal(idSucursal);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> eliminarCaja(int idCaja, int idSucursal) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.eliminarCaja(idCaja);
      await cargarCajasPorSucursal(idSucursal);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
  
  // Resetear para volver a la lista de cajas (Cerrar turno visualmente)
  void deseleccionarCaja() {
    state = state.copyWith(cajaSeleccionada: null, isCajaAbierta: false);
  }
}

final cajaProvider = NotifierProvider<CajaNotifier, CajaState>(CajaNotifier.new);