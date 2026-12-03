import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/data/repositories/practicantes/practicantes_repository.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/departamento/departamento.dart';
import 'package:ri_rh_v2/domain/models/practicante/practicante.dart';
import 'package:ri_rh_v2/domain/models/puestos/puesto.dart';
import 'package:ri_rh_v2/domain/models/universidad/universidad.dart';
import 'package:ri_rh_v2/domain/models/user/user.dart';
import 'package:ri_rh_v2/utils/result.dart';
import 'package:ri_rh_v2/domain/models/baja_abandono/revision_abandono.dart';

String _estadoToApiValue(StatusPracticante estado) => switch (estado) {
  StatusPracticante.alta => 'alta',
  StatusPracticante.procesoBaja => 'proceso_baja',
  StatusPracticante.baja => 'baja',
};

class PracticantesRepositoryRemote extends PracticantesRepository {
  PracticantesRepositoryRemote({
    required this._log,
    required this._apiClient,
  });
  
  final AppLogger _log;
  final ApiClient _apiClient;

  List<User>? _cachedUsers;
  List<Puesto>? _cachedPuestos;
  List<Universidad>? _cachedUniversidades;
  List<Departamento>? _cachedDepartamentos;

  @override
  Future<Result<List<Practicante>>> getPracticantes() async {
    try {
      await Future.wait([_cacheUsers(), _cachePuestos(), _cacheUniversidades()]);
    } on Exception catch (e) {
      _log.warning('Failed to cache dependencies for practicantes', error: e);
      return Result.error(e);
    }

    try {
      final resultPracticantes = await _apiClient.getPracticantes();
      switch (resultPracticantes) {
        case Error():
          _log.warning('Failed to fetch practicantes', error: resultPracticantes.error);
          return Result.error(resultPracticantes.error);
        case Ok():
      }
      final practicantes = resultPracticantes.value
      .map((apiPracticante) => Practicante.fromApiModel(
        model: apiPracticante,
        users: _cachedUsers!,
        universidades: _cachedUniversidades!,
        puestos: _cachedPuestos!,
      )).toList();
      return Result.ok(practicantes);
    } on Exception catch (e, stackTrace) {
      _log.error('Failed mapping practicantes', error: e, stackTrace: stackTrace);
      return Result.error(e);
    }
  }

  @override
  Future<Result<Practicante>> getPracticante(int id) async {
    try {
      await Future.wait([_cacheUsers(), _cachePuestos(), _cacheUniversidades()]);
    } on Exception catch (e) {
      return Result.error(e);
    }

    try {
      final resultPracticante = await _apiClient.getPracticante(id);
      switch (resultPracticante) {
        case Error():
          _log.warning('Failed to fetch practicante with ID $id', error: resultPracticante.error);
          return Result.error(resultPracticante.error);
        case Ok():
      }
      final practicante = Practicante.fromApiModel(
        model: resultPracticante.value,
        users: _cachedUsers!,
        puestos: _cachedPuestos!,
        universidades: _cachedUniversidades!,
      );
      return Result.ok(practicante);
    } on Exception catch (e, stackTrace) {
      _log.error('Failed mapping practicante', error: e, stackTrace: stackTrace);
      return Result.error(e);
    }
  }

  Future<void> _cacheUsers() async {
    if (_cachedUsers == null) {
      final resultUsers = await _apiClient.getUsers();
      switch (resultUsers) {
        case Error():
          throw resultUsers.error;
        case Ok():
      }

      _cachedUsers = resultUsers.value;
    }
  }

  Future<void> _cachePuestos() async {
    if (_cachedPuestos == null) {
      final resultPuestos = await _apiClient.getPuestos();
      switch (resultPuestos) {
        case Error():
          throw resultPuestos.error;
        case Ok():
      }

      _cachedPuestos = resultPuestos.value;
    }
  }

  Future<void> _cacheUniversidades() async {
    if (_cachedUniversidades == null) {
      final resultUniversidades = await _apiClient.getUniversidades();
      switch (resultUniversidades) {
        case Error():
          throw resultUniversidades.error;
        case Ok():
      }

      _cachedUniversidades = resultUniversidades.value;
    }
  }

  @override
  void invalidateCache() {
    _cachedUsers = null;
  }

  @override
  Future<Result<void>> asignarFechaTerminacion(int practicanteId, DateTime fecha) async {
    final result = await _apiClient.asignarFechaTerminacionPracticante(practicanteId, fecha);
    if (result case Error()) {
      _log.warning('Failed to asignar fecha de terminacion de practicante', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<String>> cambiarEstado(int practicanteId, StatusPracticante nuevoEstado, {
    String? motivoBaja,
    DateTime? fechaBaja,
    PlatformFile? cartaLiberacion,
  }) async {
    final result = await _apiClient.cambiarEstadoPracticante(
      practicanteId,
      estado: _estadoToApiValue(nuevoEstado),
      motivoBaja: motivoBaja,
      fechaBaja: fechaBaja,
      cartaLiberacion: cartaLiberacion,
    );
    switch (result) {
      case Error():
        _log.warning('Failed to cambiar estado de practicante', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    return Result.ok(result.value);
  }

  @override
  Future<Result<Practicante>> createPracticante(PracticanteCreateParams params) async {
    final result = await _apiClient.createPracticante(params);
    switch (result) {
      case Error():
        _log.warning('Failed to create practicante', error: result.error);
        return Result.error(result.error);
      case Ok():
    }

    invalidateCache();

    try {
      await Future.wait([_cacheUsers(), _cachePuestos(), _cacheUniversidades()]);
      final practicante = Practicante.fromApiModel(
        model: result.value,
        users: _cachedUsers!,
        puestos: _cachedPuestos!,
        universidades: _cachedUniversidades!,
      );
      return Result.ok(practicante);
    } on Exception catch (e, stackTrace) {
      _log.error('Failed mapping newly created practicante', error: e, stackTrace: stackTrace);
      return Result.error(e);
    }
  }

  @override
  Future<Result<List<Puesto>>> getPuestos() async {
    try {
      await _cachePuestos();
      return Result.ok(_cachedPuestos!);
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  @override
  Future<Result<List<Universidad>>> getUniversidades() async {
    try {
      await _cacheUniversidades();
      return Result.ok(_cachedUniversidades!);
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  @override
  Future<Result<Puesto>> createPuesto(String nombre, String tipos) async {
    // Los puestos de practicantes/residentes no se reclutan por el flujo de
    // Reclutamiento -- nunca llevan rol/responsabilidades/tabulador ni
    // cuestionarios, así que quedan exentos del requisito explícitamente
    // (ver PuestoSerializer.validate() en el backend).
    final result = await _apiClient.createPuesto(nombre, tipos, requiereInformacionCompleta: false);
    switch (result) {
      case Error():
        _log.warning('Failed to create puesto', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    _cachedPuestos = null;
    return Result.ok(result.value);
  }

  @override
  Future<Result<Universidad>> createUniversidad(String nombre, String direccion, String numeroContacto) async {
    final result = await _apiClient.createUniversidad(nombre, direccion, numeroContacto);
    switch (result) {
      case Error():
        _log.warning('Failed to create universidad', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    _cachedUniversidades = null;
    return Result.ok(result.value);
  }

  @override
  Future<Result<List<Departamento>>> getDepartamentos() async {
    if (_cachedDepartamentos != null) {
      return Result.ok(_cachedDepartamentos!);
    }
    final result = await _apiClient.getDepartamentos();
    switch (result) {
      case Error():
        _log.warning('Failed to fetch departamentos', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    _cachedDepartamentos = result.value;
    return Result.ok(_cachedDepartamentos!);
  }

  @override
  Future<Result<RevisionAbandono>> revisionAbandono(int practicanteId) async {
    final result = await _apiClient.revisionAbandonoPracticante(practicanteId);
    if (result case Error()) {
      _log.warning('Failed to get revision de abandono de practicante', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<void>> bajaPorAbandono(BajaAbandonoParams params) async {
    final result = await _apiClient.bajaPorAbandonoPracticante(params);
    if (result case Error()) {
      _log.warning('Failed to forzar baja por abandono de practicante', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<CredencialesGeneradas>> regenerarPassword(int practicanteId) async {
    final result = await _apiClient.regenerarPasswordPracticante(practicanteId);
    switch (result) {
      case Error():
        _log.warning('Failed to regenerar password de practicante', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    return Result.ok(result.value);
  }

  @override
  Future<Result<EvaluacionPracticanteDetalle>> getEvaluacion(String token, {bool publica = false}) async {
    final result = await _apiClient.getEvaluacionPracticante(token, publica: publica);
    if (result case Error()) {
      _log.warning('Failed to get evaluacion de practicante', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<void>> responderEvaluacion(
    String token,
    EvaluacionPracticanteRespuesta respuesta, {
    String? motivo,
    PropuestaContratacion? contratacion,
    bool publica = false,
  }) async {
    final result = await _apiClient.responderEvaluacionPracticante(
      token,
      respuesta,
      motivo: motivo,
      contratacion: contratacion,
      publica: publica,
    );
    if (result case Error()) {
      _log.warning('Failed to responder evaluacion de practicante', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<List<PracticantePorEvaluarItem>>> getMisEvaluacionesPendientes() async {
    final result = await _apiClient.getMisEvaluacionesPendientesPracticantes();
    if (result case Error()) {
      _log.warning('Failed to get practicantes por evaluar', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<List<SeguimientoPracticanteItem>>> getSeguimientoEvaluaciones() async {
    final result = await _apiClient.getSeguimientoEvaluacionesPracticantes();
    if (result case Error()) {
      _log.warning('Failed to get seguimiento de evaluaciones de practicantes', error: result.error);
    }
    return result;
  }
}