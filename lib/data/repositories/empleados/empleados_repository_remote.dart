import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/departamento/departamento.dart';
import 'package:ri_rh_v2/domain/models/empleados/datos_contrato.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/empleados/tipo_contrato.dart';
import 'package:ri_rh_v2/domain/models/puestos/puesto.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/domain/models/user/user.dart';
import 'package:ri_rh_v2/utils/result.dart';
import 'package:ri_rh_v2/domain/models/baja_abandono/revision_abandono.dart';

String _estatusToApiValue(EmpleadoEstatus estatus) => switch (estatus) {
  EmpleadoEstatus.activo => 'activo',
  EmpleadoEstatus.procesoFiniquito => 'proceso_finiquito',
  EmpleadoEstatus.finiquitado => 'finiquitado',
};

class EmpleadosRepositoryRemote extends EmpleadosRepository {
  EmpleadosRepositoryRemote({
    required this._log,
    required this._apiClient,
  });

  final AppLogger _log;
  final ApiClient _apiClient;

  List<Puesto>? _cachedPuestos;
  List<Departamento>? _cachedDepartamentos;
  List<User>? _cachedUsers;
  List<Empleado>? _cachedEmpleados;
  DateTime _cacheTime = DateTime(1970, 01, 01);


  @override
  Future<Result<Empleado>> getEmpleado(int id) async {
    if (!isEmpleadosCacheExpired) {
      final index = _cachedEmpleados!.indexWhere((emp) => emp.base.id == id);
      if (index == -1) {
        return Result.error(Exception('Empleado not found'));
      }

      return Result.ok(_cachedEmpleados![index]);
    }

    await Future.wait([_cachePuestos(), _cacheUsers()]);

    final resultEmpleado = await _apiClient.getEmpleado(id);
    switch (resultEmpleado) {
      case Error():
        _log.warning('Failed to fetch empleados', error: resultEmpleado.error);
        return Result.error(resultEmpleado.error);
      case Ok():
    }

    try {
      final empleado = Empleado.fromApiModel(
        model: resultEmpleado.value,
        users: _cachedUsers!,
        puestos: _cachedPuestos!,
      );
      return Result.ok(empleado);
    } on Exception catch (e, stackTrace) {
      _log.error('Failed mapping empleado', error: e, stackTrace: stackTrace);
      return Result.error(e);
    }
  }

  @override
  Future<Result<List<Empleado>>> getEmpleados() async {
    if (!isEmpleadosCacheExpired) {
      return Result.ok(_cachedEmpleados!);
    }

    try {
      await Future.wait([_cachePuestos(), _cacheUsers()]);
    } on Exception catch (e) {
      return Result.error(e);
    }

    final result = await _apiClient.getEmpleados();
    switch(result) {
      case Error():
        _cachedEmpleados = null;
        return Result.error(result.error);
      case Ok():
    }

    try {
      _cachedEmpleados = result.value
      .map((apiEmpleado) => Empleado.fromApiModel(
        model: apiEmpleado,
        users: _cachedUsers!,
        puestos: _cachedPuestos!,
      )).toList();
    } on Exception catch (e, stackTrace) {
      _log.error('Failed to map empleados', error: e, stackTrace: stackTrace);
      return Result.error(e);
    }
    _cacheTime = DateTime.now();

    return Result.ok(_cachedEmpleados!);
  }

  Future<void> _cacheUsers() async {
    if (_cachedUsers == null) {
      final resultUsers = await _apiClient.getUsers();
      switch (resultUsers) {
        case Error():
          _log.warning('Failed to fetch users for empleados', error: resultUsers.error);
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
          _log.warning('Failed to fetch puestos for empleados', error: resultPuestos.error);
          throw resultPuestos.error;
        case Ok():
      }
      _cachedPuestos = resultPuestos.value;
    }
  }

  bool get isEmpleadosCacheExpired {
    return _cachedEmpleados == null || _cacheTime.difference(DateTime.now()).abs().inMinutes > 5;
  }

  @override
  void invalidateCache() {
    _cachedUsers = null;
    _cachedEmpleados = null;
    _cacheTime = DateTime(1970, 01, 01);
  }

  @override
  Future<Result<void>> capturarContrato(int empleadoId, TipoContrato tipo, DateTime? fechaTerminacion) =>
      _apiClient.capturarContratoEmpleado(empleadoId, tipo, fechaTerminacion);

  @override
  Future<Result<Empleado>> createEmpleado(EmpleadoCreateParams params) async {
    final result = await _apiClient.createEmpleado(params);
    switch (result) {
      case Error():
        _log.warning('Failed to create empleado', error: result.error);
        return Result.error(result.error);
      case Ok():
    }

    invalidateCache();

    try {
      await Future.wait([_cachePuestos(), _cacheUsers()]);
      final empleado = Empleado.fromApiModel(
        model: result.value,
        users: _cachedUsers!,
        puestos: _cachedPuestos!,
      );
      return Result.ok(empleado);
    } on Exception catch (e, stackTrace) {
      _log.error('Failed mapping newly created empleado', error: e, stackTrace: stackTrace);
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
  Future<Result<Puesto>> createPuesto(
    String nombre,
    String tipos, {
    String? rol,
    String? responsabilidades,
    List<int>? departamentoIds,
    List<PreguntaPuesto>? preguntas,
  }) async {
    final result = await _apiClient.createPuesto(
      nombre,
      tipos,
      rol: rol,
      responsabilidades: responsabilidades,
      departamentoIds: departamentoIds,
      preguntas: preguntas,
    );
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
  Future<Result<Puesto>> uploadTabuladorSalarial(int puestoId, PlatformFile file) async {
    final result = await _apiClient.uploadTabuladorSalarial(puestoId, file);
    switch (result) {
      case Error():
        _log.warning('Failed to upload tabulador salarial', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    _cachedPuestos = null;
    return Result.ok(result.value);
  }

  @override
  Future<Result<Puesto>> updatePuesto(
    int id, {
    required String nombre,
    required String tipos,
    String? rol,
    String? responsabilidades,
    List<int>? departamentoIds,
    List<PreguntaPuesto>? preguntas,
  }) async {
    final result = await _apiClient.updatePuesto(
      id,
      nombre: nombre,
      tipos: tipos,
      rol: rol,
      responsabilidades: responsabilidades,
      departamentoIds: departamentoIds,
      preguntas: preguntas,
    );
    switch (result) {
      case Error():
        _log.warning('Failed to update puesto', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    _cachedPuestos = null;
    return Result.ok(result.value);
  }

  @override
  Future<Result<void>> deletePuesto(int id) async {
    final result = await _apiClient.deletePuesto(id);
    switch (result) {
      case Error():
        _log.warning('Failed to delete puesto', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    _cachedPuestos = null;
    return const Result.ok(null);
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
  Future<Result<String>> cambiarEstatus(int empleadoId, EmpleadoEstatus nuevoEstatus, {
    String? motivoBaja,
    DateTime? fechaBaja,
    PlatformFile? cartaRenuncia,
    PlatformFile? finiquitoFirmado,
    PlatformFile? bajaImss,
    PlatformFile? comprobanteTransferencia,
    PlatformFile? convenioTerminacion,
  }) async {
    final result = await _apiClient.cambiarEstatusEmpleado(
      empleadoId,
      estatus: _estatusToApiValue(nuevoEstatus),
      motivoBaja: motivoBaja,
      fechaBaja: fechaBaja,
      cartaRenuncia: cartaRenuncia,
      finiquitoFirmado: finiquitoFirmado,
      bajaImss: bajaImss,
      comprobanteTransferencia: comprobanteTransferencia,
      convenioTerminacion: convenioTerminacion,
    );
    switch (result) {
      case Error():
        _log.warning('Failed to cambiar estatus de empleado', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    return Result.ok(result.value);
  }

  @override
  Future<Result<RevisionAbandono>> revisionAbandono(int empleadoId) async {
    final result = await _apiClient.revisionAbandonoEmpleado(empleadoId);
    if (result case Error()) {
      _log.warning('Failed to get revision de abandono de empleado', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<void>> bajaPorAbandono(BajaAbandonoParams params) async {
    final result = await _apiClient.bajaPorAbandonoEmpleado(params);
    if (result case Error()) {
      _log.warning('Failed to forzar baja por abandono de empleado', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<CredencialesGeneradas>> regenerarPassword(int empleadoId) async {
    final result = await _apiClient.regenerarPasswordEmpleado(empleadoId);
    switch (result) {
      case Error():
        _log.warning('Failed to regenerar password de empleado', error: result.error);
        return Result.error(result.error);
      case Ok():
    }
    return Result.ok(result.value);
  }

  @override
  Future<Result<List<AltaImssItem>>> getAltasImssLista() async {
    final result = await _apiClient.getAltasImssLista();
    if (result case Error()) {
      _log.warning('Failed to get altas IMSS lista', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<VistaPreviaAltaImss>> obtenerVistaPreviaAltaImss(int empleadoId) async {
    final result = await _apiClient.obtenerVistaPreviaAltaImss(empleadoId);
    if (result case Error()) {
      _log.warning('Failed to obtener vista previa de alta IMSS', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<void>> subirAltaImss(int empleadoId, PlatformFile archivo) async {
    final result = await _apiClient.subirAltaImss(empleadoId, archivo);
    if (result case Error()) {
      _log.warning('Failed to subir alta IMSS', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<void>> subirContratoDefinitivo(int empleadoId, PlatformFile archivo) async {
    final result = await _apiClient.subirContratoDefinitivo(empleadoId, archivo);
    if (result case Error()) {
      _log.warning('Failed to subir contrato definitivo', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<PendientesReclutamiento>> getEvaluacionesPendientesCount() async {
    final result = await _apiClient.getEvaluacionesPendientesCount();
    if (result case Error()) {
      _log.warning('Failed to get evaluaciones pendientes count', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<List<ContratoPorVencerItem>>> getContratosPorVencer() async {
    final result = await _apiClient.getContratosPorVencer();
    if (result case Error()) {
      _log.warning('Failed to get contratos por vencer', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<List<EmpleadoPorEvaluarItem>>> getMisEvaluacionesPendientes() async {
    final result = await _apiClient.getMisEvaluacionesPendientes();
    if (result case Error()) _log.warning('Failed to get mis evaluaciones pendientes', error: result.error);
    return result;
  }

  @override
  Future<Result<DatosContratoEmpleado>> getDatosContrato(int empleadoId) async {
    final result = await _apiClient.getDatosContrato(empleadoId);
    if (result case Error()) {
      _log.warning('Failed to get datos del contrato', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<DatosContratoEmpleado>> guardarDatosContrato(int empleadoId, DatosContratoCaptura captura) async {
    final result = await _apiClient.guardarDatosContrato(empleadoId, captura);
    if (result case Error()) {
      _log.warning('Failed to guardar datos del contrato', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<VistaPreviaAltaImss>> vistaPreviaDatosContrato(int empleadoId) async {
    final result = await _apiClient.vistaPreviaDatosContrato(empleadoId);
    if (result case Error()) {
      _log.warning('Failed to generar vista previa del contrato', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<FormatoBaja>> getFormatoBaja(int empleadoId) async {
    final result = await _apiClient.getFormatoBaja(empleadoId, empleado: true);
    if (result case Error()) _log.warning('Failed to get formato de baja', error: result.error);
    return result;
  }

  @override
  Future<Result<FormatoBaja>> guardarFormatoBaja(int empleadoId, FormatoBajaDatos datos) async {
    final result = await _apiClient.guardarFormatoBaja(empleadoId, datos, empleado: true);
    if (result case Error()) _log.warning('Failed to guardar formato de baja', error: result.error);
    return result;
  }

  @override
  Future<Result<VistaPreviaAltaImss>> vistaPreviaFormatoBaja(int empleadoId, FormatoBajaDatos datos) async {
    final result = await _apiClient.vistaPreviaFormatoBaja(empleadoId, datos, empleado: true);
    if (result case Error()) _log.warning('Failed to vista previa formato de baja', error: result.error);
    return result;
  }

  @override
  Future<Result<FormatoBaja>> enviarFormatoBaja(int empleadoId, FormatoBajaDatos datos) async {
    final result = await _apiClient.enviarFormatoBaja(empleadoId, datos, empleado: true);
    if (result case Error()) _log.warning('Failed to enviar formato de baja', error: result.error);
    return result;
  }

  @override
  Future<Result<DatosContratoEmpleado>> solicitarContratoManual(int empleadoId) async {
    final result = await _apiClient.solicitarContratoManual(empleadoId);
    if (result case Error()) {
      _log.warning('Failed to solicitar contrato', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<EvaluacionDetalle>> getEvaluacionDetalle(String token, {bool publica = false}) async {
    final result = await _apiClient.getEvaluacionDetalle(token, publica: publica);
    if (result case Error()) {
      _log.warning('Failed to get evaluacion detalle', error: result.error);
    }
    return result;
  }

  @override
  Future<Result<void>> responderEvaluacion(String token, EvaluacionRespuesta respuesta, {String? motivo, bool publica = false}) async {
    final result = await _apiClient.responderEvaluacion(token, respuesta, motivo: motivo, publica: publica);
    if (result case Error()) {
      _log.warning('Failed to responder evaluacion', error: result.error);
    }
    return result;
  }
}