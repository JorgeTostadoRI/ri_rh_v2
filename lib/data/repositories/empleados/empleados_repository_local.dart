import 'package:ri_rh_v2/domain/models/empleados/tipo_contrato.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/data/services/local/local_data_service.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/departamento/departamento.dart';
import 'package:ri_rh_v2/domain/models/empleados/datos_contrato.dart';
import 'package:ri_rh_v2/domain/models/empleados/empleado.dart';
import 'package:ri_rh_v2/domain/models/puestos/puesto.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/utils/result.dart';
import 'package:ri_rh_v2/domain/models/baja_abandono/revision_abandono.dart';

class EmpleadosRepositoryLocal extends EmpleadosRepository {
  EmpleadosRepositoryLocal({
    required this._localDataService,
  });

  final LocalDataService _localDataService;

  bool _initialized = false;
  final List<Empleado> _empleados = List.empty(growable: true);

  Future<void> _initializeData() async {
    final empleados = await _localDataService.getEmpleados();
    _empleados.addAll(empleados);
    _initialized = true;
  }

  @override
  Future<Result<List<Empleado>>> getEmpleados() async {
    if (!_initialized) await _initializeData();

    final empleados = _empleados.toList();
    return Result.ok(empleados);
  }

  @override
  Future<Result<Empleado>> getEmpleado(int id) async {
    if (!_initialized) await _initializeData();

    final index = _empleados.indexWhere((emp) => emp.base.id == id);
    if (index == -1) {
      return Result.error(Exception('Not found'));
    }

    return Result.ok(_empleados[index]);
  }

  @override
  void invalidateCache() {
    _initialized = false;
    _empleados.clear();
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
    return const Result.ok('Estatus actualizado correctamente');
  }

  @override
  Future<Result<void>> capturarContrato(int empleadoId, TipoContrato tipo, DateTime? fechaTerminacion) async =>
      const Result.ok(null);

  @override
  Future<Result<Empleado>> createEmpleado(EmpleadoCreateParams params) async {
    return Result.error(Exception('No soportado en modo local'));
  }

  @override
  Future<Result<List<Puesto>>> getPuestos() async {
    return const Result.ok([]);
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
    return Result.ok(Puesto(
      nombre: nombre,
      tipo: TipoPuesto.values.byName(tipos),
      rol: rol,
      responsabilidades: responsabilidades ?? '',
      departamentos: departamentoIds ?? const [],
      preguntas: preguntas ?? const [],
    ));
  }

  @override
  Future<Result<Puesto>> uploadTabuladorSalarial(int puestoId, PlatformFile file) async {
    return Result.error(Exception('No soportado en modo local'));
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
    return Result.error(Exception('No soportado en modo local'));
  }

  @override
  Future<Result<void>> deletePuesto(int id) async {
    return Result.error(Exception('No soportado en modo local'));
  }

  @override
  Future<Result<List<Departamento>>> getDepartamentos() async {
    return const Result.ok([]);
  }

  @override
  Future<Result<RevisionAbandono>> revisionAbandono(int empleadoId) async {
    return Result.error(Exception('No soportado en modo local'));
  }

  @override
  Future<Result<void>> bajaPorAbandono(BajaAbandonoParams params) async {
    return Result.error(Exception('No soportado en modo local'));
  }

  @override
  Future<Result<CredencialesGeneradas>> regenerarPassword(int empleadoId) async {
    return Result.error(Exception('No soportado en modo local'));
  }

  @override
  Future<Result<List<AltaImssItem>>> getAltasImssLista() async {
    return const Result.ok([]);
  }

  @override
  Future<Result<VistaPreviaAltaImss>> obtenerVistaPreviaAltaImss(int empleadoId) async {
    return const Result.ok((url: 'https://example.com/fake.pdf', nombreArchivo: 'fake.pdf'));
  }

  @override
  Future<Result<void>> subirAltaImss(int empleadoId, PlatformFile archivo) async {
    return const Result.ok(null);
  }

  @override
  Future<Result<PendientesReclutamiento>> getEvaluacionesPendientesCount() async {
    return const Result.ok((total: 0, faltas: 0));
  }

  @override
  Future<Result<List<ContratoPorVencerItem>>> getContratosPorVencer() async {
    return const Result.ok([]);
  }

  @override
  Future<Result<List<EmpleadoPorEvaluarItem>>> getMisEvaluacionesPendientes() async => const Result.ok([]);

  static const _expediente = ExpedienteContrato(nombreCompleto: 'Empleado de prueba', puesto: 'Auxiliar');

  @override
  Future<Result<DatosContratoEmpleado>> getDatosContrato(int empleadoId) async {
    return const Result.ok(DatosContratoEmpleado(captura: DatosContratoCaptura(), expediente: _expediente));
  }

  @override
  Future<Result<DatosContratoEmpleado>> guardarDatosContrato(int empleadoId, DatosContratoCaptura captura) async {
    return Result.ok(DatosContratoEmpleado(captura: captura, expediente: _expediente));
  }

  @override
  Future<Result<VistaPreviaAltaImss>> vistaPreviaDatosContrato(int empleadoId) async {
    return Result.error(Exception('Vista previa no disponible en modo local'));
  }

  static const _formatoBaja = FormatoBaja(estado: 'pendiente', datos: FormatoBajaDatos(nombre: 'Empleado de prueba'));

  @override
  Future<Result<FormatoBaja>> getFormatoBaja(int empleadoId) async => const Result.ok(_formatoBaja);

  @override
  Future<Result<FormatoBaja>> guardarFormatoBaja(int empleadoId, FormatoBajaDatos datos) async =>
      Result.ok(_formatoBaja.copyWith(datos: datos));

  @override
  Future<Result<VistaPreviaAltaImss>> vistaPreviaFormatoBaja(int empleadoId, FormatoBajaDatos datos) async =>
      Result.error(Exception('Vista previa no disponible en modo local'));

  @override
  Future<Result<FormatoBaja>> enviarFormatoBaja(int empleadoId, FormatoBajaDatos datos) async =>
      Result.ok(_formatoBaja.copyWith(estado: 'con_abogadas', datos: datos, enviadoEn: DateTime.now()));

  @override
  Future<Result<DatosContratoEmpleado>> solicitarContratoManual(int empleadoId) async {
    return Result.ok(DatosContratoEmpleado(
      captura: const DatosContratoCaptura(),
      expediente: _expediente,
      contratoSolicitadoEn: DateTime.now(),
    ));
  }

  @override
  Future<Result<void>> subirContratoDefinitivo(int empleadoId, PlatformFile archivo) async {
    return const Result.ok(null);
  }

  @override
  Future<Result<EvaluacionDetalle>> getEvaluacionDetalle(String token, {bool publica = false}) async {
    return const Result.ok((
      nombreCompleto: 'Empleado de prueba',
      puesto: 'Puesto de prueba',
      fechaVencimientoPeriodo: null,
      evaluacionRespuesta: null,
      evaluacionMotivoNoRenovacion: '',
      evaluacionRespondidaEn: null,
      vieneDeReclutamiento: true,
    ));
  }

  @override
  Future<Result<void>> responderEvaluacion(String token, EvaluacionRespuesta respuesta, {String? motivo, bool publica = false}) async {
    return const Result.ok(null);
  }
}