import 'package:file_picker/file_picker.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/data/services/api/api_client.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato_detalle.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/domain/models/vacantes/solicitud_vacante.dart';
import 'package:ri_rh_v2/utils/result.dart';

class VacantesRepositoryRemote extends VacantesRepository {
  VacantesRepositoryRemote({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<Result<List<SolicitudVacante>>> getSolicitudes() async {
    return _apiClient.getSolicitudesVacante();
  }

  @override
  Future<Result<int>> getSolicitudesPendientesCount() async {
    return _apiClient.getSolicitudesVacantePendientesCount();
  }

  @override
  Future<Result<Faltas30Dias>> getFaltas30Dias() => _apiClient.getFaltas30Dias();

  @override
  Future<Result<FaltaDia>> getFaltaDia(int usuarioId, DateTime fecha) => _apiClient.getFaltaDia(usuarioId, fecha);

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
    return _apiClient.solicitarVacanteReemplazo(
      usuarioId: usuarioId,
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
    return _apiClient.createSolicitudVacante(
      puestoId: puestoId,
      rol: rol,
      cantidad: cantidad,
      area: area,
      turnoId: turnoId,
      justificacion: justificacion,
    );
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
    return _apiClient.updateSolicitudVacante(
      id,
      puestoId: puestoId,
      rol: rol,
      cantidad: cantidad,
      area: area,
      turnoId: turnoId,
      justificacion: justificacion,
    );
  }

  @override
  Future<Result<SolicitudVacante>> cambiarEstatus(int id, String estatus) async {
    return _apiClient.cambiarEstatusSolicitudVacante(id, estatus);
  }

  @override
  Future<Result<SolicitudVacante>> iniciarCandidato({
    required int id,
    required String nombre,
    required String correo,
    required PlatformFile cartaOferta,
  }) async {
    return _apiClient.iniciarCandidato(id, nombre: nombre, correo: correo, cartaOferta: cartaOferta);
  }

  @override
  Future<Result<SolicitudVacante>> retroalimentar(int id, String comentario) async {
    return _apiClient.retroalimentarSolicitudVacante(id, comentario);
  }

  @override
  Future<Result<SolicitudVacante>> reenviarInvitacion(int candidatoId) async {
    return _apiClient.reenviarInvitacionCandidato(candidatoId);
  }

  @override
  Future<Result<SolicitudVacante>> cancelarCandidato(int candidatoId) async {
    return _apiClient.cancelarCandidato(candidatoId);
  }

  @override
  Future<Result<SolicitudVacante>> iniciarContratacionPracticante({
    required int id,
    required String correo,
    required PlatformFile cartaOferta,
  }) async {
    return _apiClient.iniciarContratacionPracticante(id, correo: correo, cartaOferta: cartaOferta);
  }

  @override
  Future<Result<CandidatoDetalle>> getCandidatoDetalle(int id) async {
    return _apiClient.getCandidatoDetalle(id);
  }

  @override
  Future<Result<CandidatoDetalle>> actualizarDetalleContratacion(DetalleContratacionParams params) async {
    return _apiClient.actualizarDetalleContratacion(params);
  }

  @override
  Future<Result<CandidatoDetalle>> solicitarContrato(int id) async {
    return _apiClient.solicitarContrato(id);
  }

  @override
  Future<Result<CandidatoDetalle>> rechazarDocumentacion(int id, String motivo) async {
    return _apiClient.rechazarDocumentacion(id, motivo);
  }

  @override
  Future<Result<VistaPreviaDocumentos>> obtenerVistaPreviaDocumentos(int id) async {
    return _apiClient.obtenerVistaPreviaDocumentos(id);
  }

  @override
  Future<Result<AltaCompletada>> completarAltaCandidato(int id, CompletarAltaParams params) async {
    return _apiClient.completarAltaCandidato(id, params);
  }

  @override
  Future<Result<FormatoBaja>> getFormatoBaja(int id) => _apiClient.getFormatoBaja(id);

  @override
  Future<Result<FormatoBaja>> guardarFormatoBaja(int id, FormatoBajaDatos datos) =>
      _apiClient.guardarFormatoBaja(id, datos);

  @override
  Future<Result<VistaPreviaDocumentos>> vistaPreviaFormatoBaja(int id, FormatoBajaDatos datos) =>
      _apiClient.vistaPreviaFormatoBaja(id, datos);

  @override
  Future<Result<FormatoBaja>> enviarFormatoBaja(int id, FormatoBajaDatos datos) =>
      _apiClient.enviarFormatoBaja(id, datos);
}
