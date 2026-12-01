import 'package:flutter/material.dart';
import 'package:ri_rh_v2/data/repositories/empleados/empleados_repository.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato.dart';
import 'package:ri_rh_v2/domain/models/vacantes/candidato_detalle.dart';
import 'package:ri_rh_v2/domain/models/vacantes/formato_baja.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

class CandidatoRevisionViewmodel extends ChangeNotifier {
  CandidatoRevisionViewmodel({
    required this.candidatoId,
    required AppLogger log,
    required VacantesRepository vacantesRepository,
    required EmpleadosRepository empleadosRepository,
  }) : _log = log,
       _vacantesRepository = vacantesRepository,
       _empleadosRepository = empleadosRepository {
    load = Command1(_load)..execute(candidatoId);
    guardarDetalles = Command1(_guardarDetalles);
    solicitarContrato = Command1(_solicitarContrato);
    rechazarDocumentacion = Command1(_rechazarDocumentacion);
    vistaPreviaDocumentos = Command1(_vistaPreviaDocumentos);
    completarAlta = Command1(_completarAlta);
    loadFormatoBaja = Command0(_loadFormatoBaja);
    guardarFormatoBaja = Command1(_guardarFormatoBaja);
    vistaPreviaFormatoBaja = Command1(_vistaPreviaFormatoBaja);
    enviarFormatoBaja = Command1(_enviarFormatoBaja);
  }

  final int candidatoId;
  final AppLogger _log;
  final VacantesRepository _vacantesRepository;
  final EmpleadosRepository _empleadosRepository;

  late final Command1<CandidatoDetalle, int> load;
  CandidatoDetalle? _candidato;
  CandidatoDetalle? get candidato => _candidato;

  late final Command1<CandidatoDetalle, DetalleContratacionParams> guardarDetalles;
  /// Guardan primero lo que hay en pantalla (y esperan a que termine) antes
  /// de generar el documento -- si no, el backend lo armaría con lo que
  /// tenía guardado antes.
  late final Command1<CandidatoDetalle, DetalleContratacionParams> solicitarContrato;
  late final Command1<CandidatoDetalle, String> rechazarDocumentacion;
  late final Command1<VistaPreviaDocumentos, DetalleContratacionParams> vistaPreviaDocumentos;
  late final Command1<AltaCompletada, CompletarAltaParams> completarAlta;

  /// Formato de BAJAS: solo si el jefe no le renovó (ver
  /// `CandidatoDetalle.formatoBajaEstado`); se carga junto con el candidato.
  late final Command0<FormatoBaja> loadFormatoBaja;
  late final Command1<FormatoBaja, FormatoBajaDatos> guardarFormatoBaja;
  late final Command1<VistaPreviaDocumentos, FormatoBajaDatos> vistaPreviaFormatoBaja;
  late final Command1<FormatoBaja, FormatoBajaDatos> enviarFormatoBaja;
  FormatoBaja? _formatoBaja;
  FormatoBaja? get formatoBaja => _formatoBaja;

  Future<Result<CandidatoDetalle>> _load(int id) async {
    final result = await _vacantesRepository.getCandidatoDetalle(id);
    switch (result) {
      case Error():
        _log.warning('Failed to load candidato detalle', error: result.error);
      case Ok():
        _candidato = result.value;
        if (result.value.formatoBajaEstado != null) loadFormatoBaja.execute();
    }
    notifyListeners();
    return result;
  }

  Future<Result<CandidatoDetalle>> _guardarDetalles(DetalleContratacionParams params) async {
    final result = await _vacantesRepository.actualizarDetalleContratacion(params);
    switch (result) {
      case Error():
        _log.warning('Failed to update detalle contratacion', error: result.error);
      case Ok():
        _candidato = result.value;
    }
    notifyListeners();
    return result;
  }

  Future<Result<CandidatoDetalle>> _solicitarContrato(DetalleContratacionParams params) async {
    final guardado = await _guardarDetalles(params);
    if (guardado is Error<CandidatoDetalle>) return guardado;

    final result = await _vacantesRepository.solicitarContrato(candidatoId);
    switch (result) {
      case Error():
        _log.warning('Failed to solicitar contrato', error: result.error);
      case Ok():
        _candidato = result.value;
    }
    notifyListeners();
    return result;
  }

  Future<Result<CandidatoDetalle>> _rechazarDocumentacion(String motivo) async {
    final result = await _vacantesRepository.rechazarDocumentacion(candidatoId, motivo);
    switch (result) {
      case Error():
        _log.warning('Failed to rechazar documentacion', error: result.error);
      case Ok():
        _candidato = result.value;
    }
    notifyListeners();
    return result;
  }

  Future<Result<VistaPreviaDocumentos>> _vistaPreviaDocumentos(DetalleContratacionParams params) async {
    final guardado = await _guardarDetalles(params);
    if (guardado is Error<CandidatoDetalle>) return Result.error(guardado.error);

    final result = await _vacantesRepository.obtenerVistaPreviaDocumentos(candidatoId);
    if (result case Error()) {
      _log.warning('Failed to obtener vista previa de documentos', error: result.error);
    }
    return result;
  }

  Future<Result<AltaCompletada>> _completarAlta(CompletarAltaParams params) async {
    final result = await _vacantesRepository.completarAltaCandidato(candidatoId, params);
    switch (result) {
      case Error():
        _log.warning('Failed to completar alta', error: result.error);
      case Ok():
        final actual = _candidato;
        if (actual != null) {
          _candidato = actual.copyWith(
            estado: CandidatoEstado.contratado,
            empleado: result.value.empleadoId,
          );
        }
        // El Empleado se crea del lado del backend sin pasar por
        // EmpleadosRepository.createEmpleado -- hay que invalidar su cache
        // para que el expediente/la lista lo vean sin esperar a que expire.
        _empleadosRepository.invalidateCache();
    }
    notifyListeners();
    return result;
  }

  Future<Result<FormatoBaja>> _loadFormatoBaja() async {
    final result = await _vacantesRepository.getFormatoBaja(candidatoId);
    switch (result) {
      case Error():
        _log.warning('Failed to load formato de baja', error: result.error);
      case Ok():
        _formatoBaja = result.value;
    }
    notifyListeners();
    return result;
  }

  Future<Result<FormatoBaja>> _guardarFormatoBaja(FormatoBajaDatos datos) async {
    final result = await _vacantesRepository.guardarFormatoBaja(candidatoId, datos);
    switch (result) {
      case Error():
        _log.warning('Failed to guardar formato de baja', error: result.error);
      case Ok():
        _formatoBaja = result.value;
    }
    notifyListeners();
    return result;
  }

  Future<Result<VistaPreviaDocumentos>> _vistaPreviaFormatoBaja(FormatoBajaDatos datos) async {
    final result = await _vacantesRepository.vistaPreviaFormatoBaja(candidatoId, datos);
    if (result case Error()) {
      _log.warning('Failed to obtener vista previa del formato de baja', error: result.error);
    }
    return result;
  }

  Future<Result<FormatoBaja>> _enviarFormatoBaja(FormatoBajaDatos datos) async {
    final result = await _vacantesRepository.enviarFormatoBaja(candidatoId, datos);
    switch (result) {
      case Error():
        _log.warning('Failed to enviar formato de baja', error: result.error);
      case Ok():
        _formatoBaja = result.value;
        _candidato = _candidato?.copyWith(formatoBajaEstado: result.value.estado);
    }
    notifyListeners();
    return result;
  }
}
