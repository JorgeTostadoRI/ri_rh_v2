import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/domain/models/credenciales_generadas/credenciales_generadas.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato_detalle.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/domain/models/vacantes/solicitud_vacante.dart';
import 'package:ri_rh_v2/utils/result.dart';

class VacantesRepositoryLocal extends VacantesRepository {
  int _sequentialId = 0;
  final _solicitudes = List<SolicitudVacante>.empty(growable: true);
  final _candidatosDetalle = <int, CandidatoDetalle>{};
  final _formatosBaja = <int, FormatoBaja>{};

  @override
  Future<Result<List<SolicitudVacante>>> getSolicitudes() async {
    return Result.ok(_solicitudes.toList());
  }

  @override
  Future<Result<int>> getSolicitudesPendientesCount() async {
    return Result.ok(_solicitudes.where((s) => s.estatus == EstatusVacante.pendiente).length);
  }

  @override
  Future<Result<Faltas30Dias>> getFaltas30Dias() async {
    final hoy = DateTime.now();
    return Result.ok((
      desde: hoy.subtract(const Duration(days: 30)),
      hasta: hoy.subtract(const Duration(days: 1)),
      umbral: 4,
      personas: <FaltasPersona>[],
    ));
  }

  @override
  Future<Result<FaltaDia>> getFaltaDia(int usuarioId, DateTime fecha) async => Result.ok((
    fecha: fecha,
    nombre: '',
    estatus: 'absent',
    estatusNombre: 'Falta',
    checadas: const <({String tipoNombre, String hora})>[],
    incidencias: const <({String tipo, String estado, DateTime inicio, DateTime fin, String motivo})>[],
    correcciones: const <({String campo, String anterior, String nuevo, String editadoPor, DateTime creada})>[],
  ));

  @override
  Future<Result<SolicitudVacante>> solicitarVacanteReemplazo({
    required int usuarioId,
    required int puestoId,
    required String rol,
    required int cantidad,
    required String area,
    required int turnoId,
    required String justificacion,
  }) {
    return createSolicitud(
      puestoId: puestoId,
      rol: rol,
      cantidad: cantidad,
      area: area,
      turnoId: turnoId,
      justificacion: justificacion,
    );
  }

  @override
  Future<Result<SolicitudVacante>> createSolicitud({
    required int puestoId,
    required String rol,
    required int cantidad,
    required String area,
    required int turnoId,
    required String justificacion,
  }) async {
    final result = SolicitudVacante(
      id: ++_sequentialId,
      puesto: puestoId,
      rol: rol,
      cantidad: cantidad,
      area: area,
      turno: turnoId,
      justificacion: justificacion,
      createdAt: DateTime.now(),
    );
    _solicitudes.add(result);
    return Result.ok(result);
  }

  @override
  Future<Result<SolicitudVacante>> updateSolicitud({
    required int id,
    required int puestoId,
    required String rol,
    required int cantidad,
    required String area,
    required int turnoId,
    required String justificacion,
  }) async {
    final index = _solicitudes.indexWhere((s) => s.id == id);
    if (index == -1) return Result.error(Exception('Not found'));
    final updated = _solicitudes[index].copyWith(
      puesto: puestoId,
      rol: rol,
      cantidad: cantidad,
      area: area,
      turno: turnoId,
      justificacion: justificacion,
    );
    _solicitudes[index] = updated;
    return Result.ok(updated);
  }

  @override
  Future<Result<SolicitudVacante>> cambiarEstatus(int id, String estatus) async {
    final index = _solicitudes.indexWhere((s) => s.id == id);
    if (index == -1) return Result.error(Exception('Not found'));
    final updated = _solicitudes[index].copyWith(estatus: EstatusVacante.values.byName(estatus));
    _solicitudes[index] = updated;
    return Result.ok(updated);
  }

  @override
  Future<Result<SolicitudVacante>> retroalimentar(int id, String comentario) async {
    final index = _solicitudes.indexWhere((s) => s.id == id);
    if (index == -1) return Result.error(Exception('Not found'));
    final updated = _solicitudes[index].copyWith(
      estatus: EstatusVacante.retroalimentacion,
      comentarioDireccion: comentario,
    );
    _solicitudes[index] = updated;
    return Result.ok(updated);
  }

  @override
  Future<Result<SolicitudVacante>> reenviarInvitacion(int candidatoId) async {
    return _cambiarEstadoCandidato(candidatoId, CandidatoEstado.iniciado);
  }

  @override
  Future<Result<SolicitudVacante>> cancelarCandidato(int candidatoId) async {
    return _cambiarEstadoCandidato(candidatoId, CandidatoEstado.cancelado);
  }

  Result<SolicitudVacante> _cambiarEstadoCandidato(int candidatoId, CandidatoEstado estado) {
    final index = _solicitudes.indexWhere((s) => s.candidatos.any((c) => c.id == candidatoId));
    if (index == -1) return Result.error(Exception('Not found'));
    final updated = _solicitudes[index].copyWith(
      candidatos: [
        for (final c in _solicitudes[index].candidatos)
          if (c.id == candidatoId) c.copyWith(estado: estado) else c,
      ],
    );
    _solicitudes[index] = updated;
    return Result.ok(updated);
  }

  @override
  Future<Result<SolicitudVacante>> iniciarContratacionPracticante({
    required int id,
    required String correo,
    required PlatformFile cartaOferta,
  }) async {
    final index = _solicitudes.indexWhere((s) => s.id == id);
    if (index == -1) return Result.error(Exception('Not found'));
    return Result.ok(_solicitudes[index]);
  }

  @override
  Future<Result<SolicitudVacante>> iniciarCandidato({
    required int id,
    required String nombre,
    required String correo,
    required PlatformFile cartaOferta,
  }) async {
    final index = _solicitudes.indexWhere((s) => s.id == id);
    if (index == -1) return Result.error(Exception('Not found'));
    final updated = _solicitudes[index].copyWith(
      candidatos: [
        ..._solicitudes[index].candidatos,
        Candidato(nombre: nombre, correo: correo, createdAt: DateTime.now()),
      ],
    );
    _solicitudes[index] = updated;
    return Result.ok(updated);
  }

  @override
  Future<Result<CandidatoDetalle>> getCandidatoDetalle(int id) async {
    final candidato = _candidatosDetalle[id] ?? CandidatoDetalle(id: id, nombre: '', correo: '');
    return Result.ok(candidato);
  }

  @override
  Future<Result<CandidatoDetalle>> actualizarDetalleContratacion(DetalleContratacionParams params) async {
    final actual = _candidatosDetalle[params.id] ?? CandidatoDetalle(id: params.id, nombre: '', correo: '');
    final actualizado = actual.copyWith(
      salarioDiario: params.salarioDiario,
      fechaIngreso: params.fechaIngreso,
      tipoContrato: params.tipoContrato,
      duracionDias: params.duracionDias,
      tipoJornada: params.tipoJornada,
      rotacionDetalle: params.rotacionDetalle,
      diasLaborados: params.diasLaborados,
      diaDescanso: params.diaDescanso,
      horaEntrada: params.horaEntrada,
      horaComidaInicio: params.horaComidaInicio,
      horaComidaFin: params.horaComidaFin,
      horaSalida: params.horaSalida,
      formaPago: params.formaPago,
      modalidadPago: params.modalidadPago,
      bonoAsistencia: params.bonoAsistencia,
      bonoPuntualidad: params.bonoPuntualidad,
      valesDespensaMonedero: params.valesDespensaMonedero,
      percibeComisiones: params.percibeComisiones,
      comisionesDetalle: params.comisionesDetalle,
      herramientas: params.herramientas,
      entregaEquipo: params.entregaEquipo,
      montoRetencionInfonavit: params.montoRetencionInfonavit,
      equiposEntregados: params.equiposEntregados,
    );
    _candidatosDetalle[params.id] = actualizado;
    return Result.ok(actualizado);
  }

  @override
  Future<Result<CandidatoDetalle>> solicitarContrato(int id) async {
    final actual = _candidatosDetalle[id] ?? CandidatoDetalle(id: id, nombre: '', correo: '');
    final actualizado = actual.copyWith(contratoSolicitadoEn: DateTime.now());
    _candidatosDetalle[id] = actualizado;
    return Result.ok(actualizado);
  }

  @override
  Future<Result<CandidatoDetalle>> rechazarDocumentacion(int id, String motivo) async {
    final actual = _candidatosDetalle[id] ?? CandidatoDetalle(id: id, nombre: '', correo: '');
    final actualizado = actual.copyWith(estado: CandidatoEstado.iniciado, motivoRechazoRh: motivo);
    _candidatosDetalle[id] = actualizado;
    return Result.ok(actualizado);
  }

  @override
  Future<Result<VistaPreviaDocumentos>> obtenerVistaPreviaDocumentos(int id) async {
    return Result.ok((url: 'https://example.com/fake.docx', nombreArchivo: 'fake.docx'));
  }

  @override
  Future<Result<AltaCompletada>> completarAltaCandidato(int id, CompletarAltaParams params) async {
    final actual = _candidatosDetalle[id] ?? CandidatoDetalle(id: id, nombre: '', correo: '');
    final actualizado = actual.copyWith(estado: CandidatoEstado.contratado, empleado: 1);
    _candidatosDetalle[id] = actualizado;
    return Result.ok((
      empleadoId: 1,
      nombreCompleto: actual.nombre,
      credenciales: const CredencialesGeneradas(username: 'FAKE.USUARIO', password: 'fake-password'),
    ));
  }

  @override
  Future<Result<FormatoBaja>> getFormatoBaja(int id) async {
    return Result.ok(_formatosBaja[id] ?? const FormatoBaja(estado: 'pendiente', datos: FormatoBajaDatos()));
  }

  @override
  Future<Result<FormatoBaja>> guardarFormatoBaja(int id, FormatoBajaDatos datos) async {
    final actual = _formatosBaja[id] ?? const FormatoBaja(estado: 'pendiente', datos: FormatoBajaDatos());
    return Result.ok(_formatosBaja[id] = actual.copyWith(datos: datos));
  }

  @override
  Future<Result<VistaPreviaDocumentos>> vistaPreviaFormatoBaja(int id, FormatoBajaDatos datos) async {
    return Result.ok((url: 'https://example.com/formato_baja.pdf', nombreArchivo: 'formato_baja.pdf'));
  }

  @override
  Future<Result<FormatoBaja>> enviarFormatoBaja(int id, FormatoBajaDatos datos) async {
    return Result.ok(
      _formatosBaja[id] = FormatoBaja(estado: 'con_abogadas', datos: datos, enviadoEn: DateTime.now()),
    );
  }
}
