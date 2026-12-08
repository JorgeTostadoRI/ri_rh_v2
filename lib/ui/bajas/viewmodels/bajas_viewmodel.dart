import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:ri_rh_v2/data/repositories/bajas/bajas_repository.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/repositories/practicantes/practicantes_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/baja_abandono/revision_abandono.dart';
import 'package:ri_rh_v2/domain/models/bajas/baja.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/practicante/practicante.dart';
import 'package:ri_rh_v2/ui/empleados/viewmodels/empleados_viewmodel.dart';
import 'package:ri_rh_v2/ui/practicantes/viewmodels/practicantes_viewmodel.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Filtro de la lista por tipo de persona.
enum FiltroBajas { todos, empleados, practicantes }

typedef SubirDocumentosParams = ({int empleadoId, Map<String, PlatformFile> archivos});

/// Sección "Bajas" (feat/2207): todo el proceso de baja desde un solo lugar.
/// Los diálogos de pasar a proceso de finiquito/baja, finiquitar, dar de
/// baja y forzar la baja por abandono son los mismos de Empleados y
/// Practicantes; por eso también se cargan sus listas (están en caché).
///
/// No carga solo: lo hace la pantalla al abrirse ([BajasScreen] se queda con
/// el primero que recibe; el router arma uno nuevo cada vez que se entra o
/// se sale de una ruta hija, como el formato de baja).
class BajasViewmodel extends ChangeNotifier {
  BajasViewmodel({
    required this._log,
    required this._bajasRepository,
    required this._empleadosRepository,
    required this._practicantesRepository,
  }) {
    load = Command0(_load);
    // Si se cambió de pestaña mientras cargaba, la carga de la nueva se
    // ignoró (ya había una corriendo): al terminar se pide la que falta.
    load.addListener(() {
      if (!load.running && !load.error && !_bajas.containsKey(_vista)) Future.microtask(load.execute);
    });
    subirDocumentos = Command1(_subirDocumentos);
    cambiarEstatusEmpleado = Command1(_cambiarEstatusEmpleado);
    cambiarEstadoPracticante = Command1(_cambiarEstadoPracticante);
    revisionAbandonoEmpleado = Command1(_empleadosRepository.revisionAbandono);
    bajaPorAbandonoEmpleado = Command1(_bajaPorAbandonoEmpleado);
    revisionAbandonoPracticante = Command1(_practicantesRepository.revisionAbandono);
    bajaPorAbandonoPracticante = Command1(_bajaPorAbandonoPracticante);
  }

  final AppLogger _log;
  final BajasRepository _bajasRepository;
  final EmpleadosRepository _empleadosRepository;
  final PracticantesRepository _practicantesRepository;

  late final Command0 load;
  late final Command1<Baja, SubirDocumentosParams> subirDocumentos;
  late final Command1<String, CambiarEstatusEmpleadoParams> cambiarEstatusEmpleado;
  late final Command1<String, CambiarEstadoPracticanteParams> cambiarEstadoPracticante;
  late final Command1<RevisionAbandono, int> revisionAbandonoEmpleado;
  late final Command1<void, BajaAbandonoParams> bajaPorAbandonoEmpleado;
  late final Command1<RevisionAbandono, int> revisionAbandonoPracticante;
  late final Command1<void, BajaAbandonoParams> bajaPorAbandonoPracticante;

  VistaBajas _vista = VistaBajas.enProceso;
  VistaBajas get vista => _vista;

  FiltroBajas _filtro = FiltroBajas.todos;
  FiltroBajas get filtro => _filtro;

  String _busqueda = '';
  String get busqueda => _busqueda;

  final Map<VistaBajas, List<Baja>> _bajas = {};
  List<Empleado> _empleados = [];
  List<Practicante> _practicantes = [];

  /// Las de la pestaña actual, con el filtro y la búsqueda.
  List<Baja> get bajas {
    final texto = _busqueda.trim().toLowerCase();
    return [
      for (final baja in _bajas[_vista] ?? const <Baja>[])
        if (_pasaFiltro(baja) && (texto.isEmpty || baja.nombre.toLowerCase().contains(texto))) baja,
    ];
  }

  /// Cuántas de la pestaña "En proceso" le tocan a RH.
  int get pendientesRh => (_bajas[VistaBajas.enProceso] ?? const []).where((baja) => baja.pendienteRh).length;

  bool _pasaFiltro(Baja baja) => switch (_filtro) {
    FiltroBajas.todos => true,
    FiltroBajas.empleados => baja.esEmpleado,
    FiltroBajas.practicantes => !baja.esEmpleado,
  };

  /// Para "Iniciar baja": quienes todavía están activos.
  List<Empleado> get empleadosActivos => [
    for (final empleado in _empleados)
      if (empleado.estatus == EmpleadoEstatus.activo) empleado,
  ];

  List<Practicante> get practicantesEnAlta => [
    for (final practicante in _practicantes)
      if (practicante.status == StatusPracticante.alta) practicante,
  ];

  Empleado? empleadoDe(Baja baja) =>
      baja.esEmpleado ? _empleados.where((empleado) => empleado.base.id == baja.id).firstOrNull : null;

  Practicante? practicanteDe(Baja baja) =>
      baja.esEmpleado ? null : _practicantes.where((practicante) => practicante.base.id == baja.id).firstOrNull;

  void cambiarVista(VistaBajas vista) {
    if (vista == _vista) return;
    _vista = vista;
    notifyListeners();
    if (!_bajas.containsKey(vista)) load.execute();
  }

  void cambiarFiltro(FiltroBajas filtro) {
    _filtro = filtro;
    notifyListeners();
  }

  void buscar(String texto) {
    _busqueda = texto;
    notifyListeners();
  }

  Future<Result<void>> _load() async {
    // La pestaña pudo cambiar mientras cargaba: se guarda en la que se pidió.
    final vista = _vista;
    final version = _version;
    final (resultBajas, resultEmpleados, resultPracticantes) = await (
      _bajasRepository.getBajas(vista),
      _empleadosRepository.getEmpleados(),
      _practicantesRepository.getPracticantes(),
    ).wait;
    switch (resultBajas) {
      case Error():
        _log.warning('Failed to load bajas', error: resultBajas.error);
        notifyListeners();
        return resultBajas;
      case Ok():
        if (version == _version) _bajas[vista] = resultBajas.value;
    }
    // Sin estas listas solo faltan los botones que abren los diálogos de
    // Empleados/Practicantes; la lista de bajas sí se muestra.
    if (resultEmpleados case Ok(:final value)) {
      _empleados = value;
    } else {
      _log.warning('Failed to load empleados for bajas');
    }
    if (resultPracticantes case Ok(:final value)) {
      _practicantes = value;
    } else {
      _log.warning('Failed to load practicantes for bajas');
    }
    notifyListeners();
    return const Result.ok(null);
  }

  /// Después de cualquier cambio: se vuelve a pedir todo (las dos pestañas
  /// pueden cambiar, ej. al finiquitar). También al volver del formato de
  /// baja.
  Future<void> recargar() => _recargar();

  Future<void> _recargar() async {
    _empleadosRepository.invalidateCache();
    _practicantesRepository.invalidateCache();
    _version++;
    _bajas.clear();
    await load.execute();
  }

  /// Sube con cada [recargar]: lo que llegue de una carga que empezó antes
  /// ya no sirve (se pide de nuevo al terminar, ver el listener de [load]).
  int _version = 0;

  Future<Result<Baja>> _subirDocumentos(SubirDocumentosParams params) async {
    final result = await _bajasRepository.subirDocumentosSeparacion(params.empleadoId, params.archivos);
    switch (result) {
      case Error():
        _log.warning('Failed to subir documentos de separación', error: result.error);
      case Ok(:final value):
        final lista = _bajas[_vista];
        final indice = lista?.indexWhere((baja) => baja.esEmpleado && baja.id == value.id) ?? -1;
        if (indice != -1) {
          lista![indice] = value;
          notifyListeners();
        }
    }
    return result;
  }

  Future<Result<String>> _cambiarEstatusEmpleado(CambiarEstatusEmpleadoParams params) async {
    final result = await _empleadosRepository.cambiarEstatus(
      params.empleadoId,
      params.nuevoEstatus,
      motivoBaja: params.motivoBaja,
      fechaBaja: params.fechaBaja,
      cartaRenuncia: params.cartaRenuncia,
      finiquitoFirmado: params.finiquitoFirmado,
      bajaImss: params.bajaImss,
      comprobanteTransferencia: params.comprobanteTransferencia,
      convenioTerminacion: params.convenioTerminacion,
    );
    if (result case Error()) {
      _log.warning('Failed to cambiar estatus de empleado', error: result.error);
      return result;
    }
    await _recargar();
    return result;
  }

  Future<Result<String>> _cambiarEstadoPracticante(CambiarEstadoPracticanteParams params) async {
    final result = await _practicantesRepository.cambiarEstado(
      params.practicanteId,
      params.nuevoEstado,
      motivoBaja: params.motivoBaja,
      fechaBaja: params.fechaBaja,
      cartaLiberacion: params.cartaLiberacion,
    );
    if (result case Error()) {
      _log.warning('Failed to cambiar estado de practicante', error: result.error);
      return result;
    }
    await _recargar();
    return result;
  }

  Future<Result<void>> _bajaPorAbandonoEmpleado(BajaAbandonoParams params) async {
    final result = await _empleadosRepository.bajaPorAbandono(params);
    if (result case Ok()) await _recargar();
    return result;
  }

  Future<Result<void>> _bajaPorAbandonoPracticante(BajaAbandonoParams params) async {
    final result = await _practicantesRepository.bajaPorAbandono(params);
    if (result case Ok()) await _recargar();
    return result;
  }
}
