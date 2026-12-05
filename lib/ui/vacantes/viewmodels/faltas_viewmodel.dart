import 'package:flutter/material.dart';
import 'package:ri_rh_v2/data/repositories/vacantes/vacantes_repository.dart';
import 'package:ri_rh_v2/data/services/logger/app_logger.dart';
import 'package:ri_rh_v2/domain/models/vacantes/solicitud_vacante.dart';
import 'package:ri_rh_v2/ui/vacantes/viewmodels/vacantes_viewmodel.dart';
import 'package:ri_rh_v2/utils/command.dart';
import 'package:ri_rh_v2/utils/result.dart';

/// Pestaña "Faltas" de Reclutamiento (solo RH): quién tiene faltas
/// injustificadas en los últimos 30 días; con 3 se va preparando lo
/// necesario y con 4 o más se puede pedir la vacante para reemplazarlo (a
/// nombre de su jefe directo). Se carga al abrir la pestaña.
class FaltasViewmodel extends ChangeNotifier {
  FaltasViewmodel({required this._log, required this._vacantesRepository}) {
    load = Command0(_load);
    solicitarVacante = Command1(_solicitarVacante);
  }

  final AppLogger _log;
  final VacantesRepository _vacantesRepository;

  late final Command0<Faltas30Dias> load;
  late final Command1<SolicitudVacante, ({int usuarioId, VacanteRowParams vacante})> solicitarVacante;

  Faltas30Dias? _datos;
  Faltas30Dias? get datos => _datos;

  Future<Result<Faltas30Dias>> _load() async {
    final result = await _vacantesRepository.getFaltas30Dias();
    switch (result) {
      case Error():
        _log.warning('Failed to load faltas 30 dias', error: result.error);
      case Ok():
        _datos = result.value;
    }
    notifyListeners();
    return result;
  }

  /// Detalle de un día (ventana al tocar la fecha de una falta).
  Future<Result<FaltaDia>> cargarDia(int usuarioId, DateTime fecha) async {
    final result = await _vacantesRepository.getFaltaDia(usuarioId, fecha);
    if (result case Error(:final error)) {
      _log.warning('Failed to load falta dia', error: error);
    }
    return result;
  }

  Future<Result<SolicitudVacante>> _solicitarVacante(({int usuarioId, VacanteRowParams vacante}) params) async {
    final vacante = params.vacante;
    final result = await _vacantesRepository.solicitarVacanteReemplazo(
      usuarioId: params.usuarioId,
      puestoId: vacante.puestoId,
      rol: vacante.rol,
      cantidad: vacante.cantidad,
      area: vacante.area,
      turnoId: vacante.turnoId,
      justificacion: vacante.justificacion,
    );
    switch (result) {
      case Error():
        _log.warning('Failed to solicitar vacante de reemplazo', error: result.error);
      case Ok():
        // Para que el renglón ya diga "Vacante solicitada".
        await load.execute();
    }
    return result;
  }
}
